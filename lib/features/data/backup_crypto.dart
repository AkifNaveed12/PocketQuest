import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Not a PocketQuest backup, damaged, or from a newer version.
class BackupUnreadable implements Exception {
  const BackupUnreadable();
}

/// Wrong passphrase, or the file was changed. The two cannot be told apart.
class BackupLocked implements Exception {
  const BackupLocked();
}

const maxBackupBytes = 50 * 1024 * 1024;

const _magic = [0x50, 0x51, 0x42, 0x4B]; // "PQBK"
const _version = 1;
const _saltAt = 14, _nonceAt = 30, _headerLength = 42, _tagLength = 16;

// OWASP's minimum for Argon2id is 19 MiB, 2 passes, 1 lane.
const _memoryKib = 19 * 1024, _passes = 2, _lanes = 1;

/// Header (magic, version, KDF settings, salt, nonce), then AES-256-GCM text and tag.
/// The header is authenticated too, so nothing in the file can be changed unnoticed.
Future<Uint8List> sealBackup(List<int> plain, String passphrase) => Isolate.run(
  () async {
    final random = Random.secure();
    final header = Uint8List(_headerLength)
      ..setAll(0, _magic)
      ..[4] = _version
      ..[13] = _lanes;
    ByteData.sublistView(header)
      ..setUint32(5, _memoryKib)
      ..setUint32(9, _passes);
    for (var i = _saltAt; i < _headerLength; i++) {
      header[i] = random.nextInt(256);
    }
    final box = await AesGcm.with256bits().encrypt(
      plain,
      secretKey: await _key(passphrase, header),
      nonce: header.sublist(_nonceAt),
      aad: header,
    );
    return Uint8List.fromList([...header, ...box.cipherText, ...box.mac.bytes]);
  },
);

Future<Uint8List> openBackup(Uint8List file, String passphrase) {
  if (file.length > maxBackupBytes ||
      file.length < _headerLength + _tagLength) {
    throw const BackupUnreadable();
  }
  for (var i = 0; i < 4; i++) {
    if (file[i] != _magic[i]) throw const BackupUnreadable();
  }
  final data = ByteData.sublistView(file);
  final memory = data.getUint32(5), passes = data.getUint32(9);
  // Bounded, so a hostile file cannot exhaust memory or run for hours.
  if (file[4] != _version ||
      memory < 8 ||
      memory > 64 * 1024 ||
      passes < 1 ||
      passes > 10 ||
      file[13] != _lanes) {
    throw const BackupUnreadable();
  }
  return Isolate.run(() async {
    final header = file.sublist(0, _headerLength);
    try {
      final plain = await AesGcm.with256bits().decrypt(
        SecretBox(
          file.sublist(_headerLength, file.length - _tagLength),
          nonce: header.sublist(_nonceAt),
          mac: Mac(file.sublist(file.length - _tagLength)),
        ),
        secretKey: await _key(passphrase, header),
        aad: header,
      );
      return Uint8List.fromList(plain);
    } on SecretBoxAuthenticationError {
      throw const BackupLocked();
    }
  });
}

Future<SecretKey> _key(String passphrase, Uint8List header) {
  final data = ByteData.sublistView(header);
  return Argon2id(
    memory: data.getUint32(5),
    iterations: data.getUint32(9),
    parallelism: header[13],
    hashLength: 32,
  ).deriveKeyFromPassword(
    password: passphrase,
    nonce: header.sublist(_saltAt, _nonceAt),
  );
}
