import 'package:flutter/material.dart';

import '../models/bank_card.dart';
import '../models/contact.dart';
import '../models/savings_pocket.dart';
import '../models/transaction.dart';

/// Data source contract. Swap [MockBankRepository] for a real API client
/// without touching the UI layer.
abstract class BankRepository {
  Future<List<Transaction>> fetchTransactions();
  Future<List<BankCard>> fetchCards();
  Future<List<SavingsPocket>> fetchPockets();
  Future<List<Contact>> fetchContacts();
}

class MockBankRepository implements BankRepository {
  MockBankRepository({DateTime? now}) : _now = now ?? DateTime.now();

  final DateTime _now;

  DateTime _ago(int days, {int hour = 12, int minute = 0}) {
    final d = _now.subtract(Duration(days: days));
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  @override
  Future<List<Transaction>> fetchTransactions() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final seed = <(String, String, double, int, int, TxCategory)>[
      ('Salary', 'Acme Corp', 4850.00, 0, 9, TxCategory.income),
      ('Blue Bottle Coffee', 'Card •• 4021', -6.40, 0, 8, TxCategory.food),
      ('Uber', 'Ride to office', -14.20, 0, 8, TxCategory.transport),
      ('Spotify', 'Subscription', -10.99, 1, 7, TxCategory.entertainment),
      ('Whole Foods', 'Groceries', -82.35, 1, 18, TxCategory.food),
      ('Sara Khan', 'Dinner split', 32.50, 2, 21, TxCategory.transfer),
      ('Electricity', 'City Power Co.', -96.10, 3, 10, TxCategory.bills),
      ('Nike', 'Online order', -129.00, 4, 15, TxCategory.shopping),
      ('Pharmacy', 'Vitamins', -24.75, 5, 11, TxCategory.health),
      ('Netflix', 'Subscription', -15.49, 6, 20, TxCategory.entertainment),
      ('Shell', 'Fuel', -48.60, 7, 17, TxCategory.transport),
      ('Freelance', 'Upwork payout', 640.00, 8, 13, TxCategory.income),
      ('Zara', 'Card •• 4021', -74.90, 9, 16, TxCategory.shopping),
      ('Internet', 'FiberNet', -45.00, 10, 9, TxCategory.bills),
      ('Sushi Bar', 'Card •• 7788', -38.20, 11, 20, TxCategory.food),
      ('Gym', 'Monthly plan', -35.00, 12, 7, TxCategory.health),
      ('Cinema', '2 tickets', -24.00, 13, 21, TxCategory.entertainment),
      ('Amazon', 'Headphones', -89.99, 15, 14, TxCategory.shopping),
      ('Metro Card', 'Top up', -30.00, 17, 8, TxCategory.transport),
      ('Pizza Place', 'Card •• 4021', -21.60, 19, 22, TxCategory.food),
      ('Water', 'City Utilities', -28.40, 21, 10, TxCategory.bills),
      ('Ali Raza', 'Rent share', -450.00, 23, 12, TxCategory.transfer),
      ('Bookstore', 'Card •• 7788', -18.50, 25, 15, TxCategory.shopping),
      ('Bakery', 'Card •• 4021', -9.80, 27, 9, TxCategory.food),
    ];
    return [
      for (var i = 0; i < seed.length; i++)
        Transaction(
          id: 'tx_$i',
          title: seed[i].$1,
          subtitle: seed[i].$2,
          amount: seed[i].$3,
          date: _ago(seed[i].$4, hour: seed[i].$5, minute: (i * 7) % 60),
          category: seed[i].$6,
        ),
    ];
  }

  @override
  Future<List<BankCard>> fetchCards() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      BankCard(
        id: 'card_1',
        holder: 'ZUNAIR SHAIKH',
        last4: '4021',
        expiry: '09/29',
        network: 'VISA',
        gradient: [Color(0xFF6A5AF9), Color(0xFF3A3AD6)],
        balance: 12480.55,
        spendLimit: 3000,
        spentThisMonth: 1845.20,
      ),
      BankCard(
        id: 'card_2',
        holder: 'ZUNAIR SHAIKH',
        last4: '7788',
        expiry: '02/28',
        network: 'MASTERCARD',
        gradient: [Color(0xFF111827), Color(0xFF374151)],
        balance: 3240.10,
        spendLimit: 1500,
        spentThisMonth: 420.75,
      ),
      BankCard(
        id: 'card_3',
        holder: 'ZUNAIR SHAIKH',
        last4: '1290',
        expiry: '11/27',
        network: 'VISA',
        gradient: [Color(0xFF0EA5A4), Color(0xFF22D3A6)],
        balance: 250.00,
        spendLimit: 300,
        spentThisMonth: 64.99,
        isVirtual: true,
      ),
    ];
  }

  @override
  Future<List<SavingsPocket>> fetchPockets() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const [
      SavingsPocket(
          name: 'Emergency fund',
          icon: Icons.health_and_safety_rounded,
          saved: 6200,
          target: 10000),
      SavingsPocket(
          name: 'Japan trip',
          icon: Icons.flight_takeoff_rounded,
          saved: 1850,
          target: 4000),
      SavingsPocket(
          name: 'New laptop',
          icon: Icons.laptop_mac_rounded,
          saved: 1320,
          target: 1600),
    ];
  }

  @override
  Future<List<Contact>> fetchContacts() async {
    return const [
      Contact(name: 'Sara', initials: 'SK', colorIndex: 1),
      Contact(name: 'Ali', initials: 'AR', colorIndex: 2),
      Contact(name: 'Hina', initials: 'HM', colorIndex: 3),
      Contact(name: 'Omar', initials: 'OF', colorIndex: 4),
      Contact(name: 'Ayesha', initials: 'AT', colorIndex: 5),
    ];
  }
}
