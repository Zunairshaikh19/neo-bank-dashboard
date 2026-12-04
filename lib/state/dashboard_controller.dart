import 'package:flutter/foundation.dart';

import '../data/models/bank_card.dart';
import '../data/models/contact.dart';
import '../data/models/savings_pocket.dart';
import '../data/models/transaction.dart';
import '../data/repositories/bank_repository.dart';

class CategorySpend {
  const CategorySpend(this.category, this.amount);
  final TxCategory category;
  final double amount;
}

enum InsightRange { week, month }

class DashboardController extends ChangeNotifier {
  DashboardController(this._repo, {DateTime? now})
      : _now = now ?? DateTime.now();

  final BankRepository _repo;
  final DateTime _now;

  bool _loading = true;
  bool _balanceHidden = false;
  InsightRange _range = InsightRange.week;
  List<Transaction> _transactions = const [];
  List<BankCard> _cards = const [];
  List<SavingsPocket> _pockets = const [];
  List<Contact> _contacts = const [];

  bool get loading => _loading;
  bool get balanceHidden => _balanceHidden;
  InsightRange get range => _range;
  List<Transaction> get transactions => _transactions;
  List<BankCard> get cards => _cards;
  List<SavingsPocket> get pockets => _pockets;
  List<Contact> get contacts => _contacts;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    final results = await Future.wait([
      _repo.fetchTransactions(),
      _repo.fetchCards(),
      _repo.fetchPockets(),
      _repo.fetchContacts(),
    ]);
    _transactions = (results[0] as List<Transaction>)
      ..sort((a, b) => b.date.compareTo(a.date));
    _cards = results[1] as List<BankCard>;
    _pockets = results[2] as List<SavingsPocket>;
    _contacts = results[3] as List<Contact>;
    _loading = false;
    notifyListeners();
  }

  void toggleBalance() {
    _balanceHidden = !_balanceHidden;
    notifyListeners();
  }

  void setRange(InsightRange range) {
    if (_range == range) return;
    _range = range;
    notifyListeners();
  }

  void toggleFreeze(String cardId) {
    _cards = [
      for (final c in _cards)
        c.id == cardId ? c.copyWith(isFrozen: !c.isFrozen) : c,
    ];
    notifyListeners();
  }

  /// Simulates sending money: adds a pending transfer to the top of the feed.
  void sendMoney(Contact to, double amount) {
    _transactions = [
      Transaction(
        id: 'tx_sent_${DateTime.now().microsecondsSinceEpoch}',
        title: to.name,
        subtitle: 'Sent just now',
        amount: -amount,
        date: DateTime.now(),
        category: TxCategory.transfer,
      ),
      ..._transactions,
    ];
    notifyListeners();
  }

  double get totalBalance => _cards.fold(0, (sum, c) => sum + c.balance);

  int get _rangeDays => _range == InsightRange.week ? 7 : 30;

  Iterable<Transaction> get _inRange {
    final start = DateTime(_now.year, _now.month, _now.day)
        .subtract(Duration(days: _rangeDays - 1));
    return _transactions.where((t) => !t.date.isBefore(start));
  }

  double get incomeInRange =>
      _inRange.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);

  double get spentInRange => _inRange
      .where((t) => t.category.isSpending)
      .fold(0, (s, t) => s + t.amount.abs());

  /// Spending per category in the selected range, biggest first.
  List<CategorySpend> get spendingByCategory {
    final map = <TxCategory, double>{};
    for (final t in _inRange.where((t) => t.category.isSpending)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount.abs();
    }
    final list = map.entries.map((e) => CategorySpend(e.key, e.value)).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  /// Daily spend totals for the chart. Week: 7 points. Month: 30 points.
  List<double> get dailySpend {
    final days = _rangeDays;
    final today = DateTime(_now.year, _now.month, _now.day);
    final buckets = List<double>.filled(days, 0);
    for (final t in _transactions.where((t) => t.category.isSpending)) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      final idx = days - 1 - today.difference(d).inDays;
      if (idx >= 0 && idx < days) buckets[idx] += t.amount.abs();
    }
    return buckets;
  }

  /// Transactions grouped by calendar day, newest first.
  Map<DateTime, List<Transaction>> get groupedTransactions {
    final map = <DateTime, List<Transaction>>{};
    for (final t in _transactions) {
      final key = DateTime(t.date.year, t.date.month, t.date.day);
      map.putIfAbsent(key, () => []).add(t);
    }
    return map;
  }
}
