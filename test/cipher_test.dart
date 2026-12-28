import 'package:flutter_test/flutter_test.dart';

import 'cipher_check.dart';

void main() =>
    test('bundled SQLite encrypts and rejects wrong keys', checkCipher);
