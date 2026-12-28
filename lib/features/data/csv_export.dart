import '../../core/database/tables.dart';
import '../../core/money.dart';
import '../ledger/entry_tile.dart' show EntryDisplay;
import '../ledger/ledger_repository.dart';

const _header = 'Date,Time,Type,Category,Amount,Currency,Description,Notes';

/// Spreadsheet-ready text. The leading mark tells Excel it is UTF-8.
String ledgerCsv(List<LedgerRow> rows, Currency currency) => [
  '\uFEFF$_header',
  for (final (:entry, :category) in rows)
    [
      entry.localDate,
      entry.recordedAt.toIso8601String().substring(11, 16),
      entry.type == EntryType.expense ? 'Expense' : 'Income',
      csvText(category.name),
      editMinor(entry.amountMinor),
      currency.code,
      csvText(entry.title),
      csvText(entry.note ?? ''),
    ].join(','),
  '',
].join('\r\n');

/// Quotes user text, and disarms text a spreadsheet would run as a formula.
String csvText(String text) {
  final risky = RegExp(r'^\s*[=+\-@＝＋－＠]|^[\t\r\n]').hasMatch(text);
  return '"${risky ? "'" : ''}${text.replaceAll('"', '""')}"';
}
