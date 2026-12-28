import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Proves the bundled SQLite really encrypts. Runs on the host and on Android.
void checkCipher() {
  final dir = Directory.systemTemp.createTempSync('pq_cipher');
  addTearDown(() => dir.deleteSync(recursive: true));
  final path = p.join(dir.path, 'ledger.db');
  const note = 'synthetic-private-note';

  Database open(String? key) {
    final db = sqlite3.open(path);
    if (key != null) db.execute("PRAGMA key = '$key'");
    return db;
  }

  final db = open('right-key');
  expect(
    db.select('PRAGMA cipher'),
    isNotEmpty,
    reason: 'plain SQLite bundled',
  );
  db
    ..execute('CREATE TABLE t (note TEXT)')
    ..execute('INSERT INTO t VALUES (?)', [note])
    ..close();

  final raw = latin1.decode(File(path).readAsBytesSync());
  expect(raw, isNot(contains('SQLite format 3')));
  expect(raw, isNot(contains(note)));

  for (final key in [null, 'wrong-key']) {
    final locked = open(key);
    expect(
      () => locked.select('SELECT * FROM t'),
      throwsA(isA<SqliteException>()),
    );
    locked.close();
  }

  final reopened = open('right-key');
  expect(reopened.select('SELECT note FROM t').single['note'], note);
  reopened.close();
}
