import 'package:flutter/material.dart';

enum TxCategory {
  food('Food & Drinks', Icons.restaurant_rounded),
  shopping('Shopping', Icons.shopping_bag_rounded),
  transport('Transport', Icons.directions_car_rounded),
  bills('Bills', Icons.receipt_long_rounded),
  entertainment('Entertainment', Icons.movie_rounded),
  health('Health', Icons.favorite_rounded),
  income('Income', Icons.south_west_rounded),
  transfer('Transfer', Icons.swap_horiz_rounded);

  const TxCategory(this.label, this.icon);
  final String label;
  final IconData icon;

  bool get isSpending => this != income && this != transfer;
}

class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.category,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Negative for money out, positive for money in.
  final double amount;
  final DateTime date;
  final TxCategory category;

  bool get isIncome => amount > 0;
}
