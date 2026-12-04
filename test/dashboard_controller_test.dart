import 'package:flutter_test/flutter_test.dart';
import 'package:neo_bank_dashboard/data/models/contact.dart';
import 'package:neo_bank_dashboard/data/models/transaction.dart';
import 'package:neo_bank_dashboard/data/repositories/bank_repository.dart';
import 'package:neo_bank_dashboard/state/dashboard_controller.dart';

void main() {
  final now = DateTime(2026, 12, 4, 18);
  late DashboardController c;

  setUp(() async {
    c = DashboardController(MockBankRepository(now: now), now: now);
    await c.load();
  });

  test('loads data and sorts transactions newest first', () {
    expect(c.loading, isFalse);
    expect(c.cards, hasLength(3));
    for (var i = 1; i < c.transactions.length; i++) {
      expect(
          c.transactions[i - 1].date.isAfter(c.transactions[i].date) ||
              c.transactions[i - 1].date == c.transactions[i].date,
          isTrue);
    }
  });

  test('total balance sums all cards', () {
    expect(c.totalBalance, closeTo(12480.55 + 3240.10 + 250.00, 0.001));
  });

  test('weekly spending excludes income and transfers', () {
    final cats = c.spendingByCategory.map((e) => e.category);
    expect(cats, isNot(contains(TxCategory.income)));
    expect(cats, isNot(contains(TxCategory.transfer)));
    expect(c.spentInRange,
        closeTo(c.dailySpend.fold<double>(0, (a, b) => a + b), 0.001));
  });

  test('switching range to month widens the window', () {
    final week = c.spentInRange;
    c.setRange(InsightRange.month);
    expect(c.dailySpend, hasLength(30));
    expect(c.spentInRange, greaterThan(week));
  });

  test('freezing a card toggles its state', () {
    final id = c.cards.first.id;
    c.toggleFreeze(id);
    expect(c.cards.first.isFrozen, isTrue);
    c.toggleFreeze(id);
    expect(c.cards.first.isFrozen, isFalse);
  });

  test('sending money adds an outgoing transfer on top', () {
    const to = Contact(name: 'Sara', initials: 'SK', colorIndex: 1);
    c.sendMoney(to, 25);
    expect(c.transactions.first.title, 'Sara');
    expect(c.transactions.first.amount, -25);
  });
}
