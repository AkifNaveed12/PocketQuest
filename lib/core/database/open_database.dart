import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

import 'app_database.dart';

/// The ledger file exists but its key is gone. Only a backup or an explicit delete can help.
class DatabaseKeyMissing implements Exception {
  const DatabaseKeyMissing();
}

/// The build bundled plain SQLite. Opening would store records unencrypted.
class CipherUnavailable implements Exception {
  const CipherUnavailable();
}

abstract interface class KeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> delete();
}

class SecureKeyStore implements KeyStore {
  const SecureKeyStore({this._name = 'ledger_db_key'});

  static const _storage = FlutterSecureStorage();
  final String _name;

  @override
  Future<String?> read() => _storage.read(key: _name);
  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);
  @override
  Future<void> delete() => _storage.delete(key: _name);
}

Future<File> ledgerFile() async =>
    File(p.join((await getApplicationSupportDirectory()).path, 'ledger.db'));

/// Opens the encrypted ledger. A new key is made only when there is no ledger to lose.
Future<AppDatabase> openLedger(File file, KeyStore keys) async {
  var key = await keys.read();
  if (!file.existsSync()) {
    key = _newKey();
    await keys.write(key);
  } else if (key == null) {
    throw const DatabaseKeyMissing();
  }
  final db = AppDatabase(encryptedExecutor(file, key));
  try {
    await db.customSelect('SELECT 1 FROM settings').get();
  } catch (_) {
    await db.close();
    rethrow;
  }
  return db;
}

/// Removes the ledger for good. The key goes last, so a failed delete never strands the records.
Future<void> deleteLedger(File file, KeyStore keys) async {
  for (final end in ['', '-wal', '-shm', '-journal']) {
    final part = File('${file.path}$end');
    if (part.existsSync()) await part.delete();
  }
  await keys.delete();
}

QueryExecutor encryptedExecutor(File file, String key) =>
    NativeDatabase.createInBackground(file, setup: (db) => _unlock(db, key));

void _unlock(Database db, String key) {
  // A real check, not an assert: release builds strip asserts.
  if (db.select('PRAGMA cipher').isEmpty) throw const CipherUnavailable();
  db.execute("PRAGMA key = '$key'"); // hex only, so quoting is safe
}

String _newKey() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 32; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
