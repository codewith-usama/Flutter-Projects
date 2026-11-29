import 'package:intl/intl.dart';
import 'package:split_mate/core/domain/balance_calculator.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/domain/settlement_engine.dart';
import 'package:split_mate/core/presentation/money_formatter.dart';

abstract final class ReportBuilder {
  static String text(GroupLedger ledger) {
    final balances = BalanceCalculator.calculate(ledger);
    final members = {for (final member in ledger.members) member.id: member};
    final suggestions = SettlementEngine.suggest(balances);
    final buffer = StringBuffer()
      ..writeln('SplitMate summary — ${ledger.group.name}')
      ..writeln('Currency: ${ledger.group.currencyCode}')
      ..writeln()
      ..writeln('Balances');
    for (final member in ledger.members) {
      final balance = balances[member.id] ?? 0;
      final status = balance > 0
          ? 'gets ${MoneyFormatter.format(balance, ledger.group.currencyCode)}'
          : balance < 0
          ? 'owes ${MoneyFormatter.format(-balance, ledger.group.currencyCode)}'
          : 'is settled';
      buffer.writeln('• ${member.displayName} $status');
    }
    buffer
      ..writeln()
      ..writeln('Suggested settlements');
    if (suggestions.isEmpty) {
      buffer.writeln('• Everyone is settled.');
    } else {
      for (final suggestion in suggestions) {
        buffer.writeln(
          '• ${members[suggestion.fromMemberId]!.displayName} pays '
          '${members[suggestion.toMemberId]!.displayName} '
          '${MoneyFormatter.format(suggestion.amountMinor, ledger.group.currencyCode)}',
        );
      }
    }
    buffer
      ..writeln()
      ..writeln(
        'SplitMate calculates shared expenses. It does not transfer money.',
      );
    return buffer.toString();
  }

  static String csv(GroupLedger ledger) {
    final members = {for (final member in ledger.members) member.id: member};
    final buffer = StringBuffer()
      ..writeln('type,date,title,member,role,amount_minor,currency');
    final date = DateFormat('yyyy-MM-dd');
    for (final expense in ledger.expenses) {
      for (final payer in expense.paidBy.entries) {
        buffer.writeln(
          'expense,${date.format(expense.occurredAt.toLocal())},'
          '${_csv(expense.title)},${_csv(members[payer.key]!.displayName)},paid,'
          '${payer.value},${expense.currencyCode}',
        );
      }
      for (final split in expense.owedBy.entries) {
        buffer.writeln(
          'expense,${date.format(expense.occurredAt.toLocal())},'
          '${_csv(expense.title)},${_csv(members[split.key]!.displayName)},owed,'
          '${split.value},${expense.currencyCode}',
        );
      }
    }
    for (final settlement in ledger.settlements) {
      buffer.writeln(
        'settlement,${date.format(settlement.occurredAt.toLocal())},'
        '${_csv(settlement.note ?? 'Recorded payment')},'
        '${_csv('${members[settlement.fromMemberId]!.displayName} -> ${members[settlement.toMemberId]!.displayName}')},'
        'paid,${settlement.amountMinor},${ledger.group.currencyCode}',
      );
    }
    return buffer.toString();
  }

  static String _csv(String value) => '"${value.replaceAll('"', '""')}"';
}
