import 'package:flutter/material.dart';

class BankCard {
  const BankCard({
    required this.id,
    required this.holder,
    required this.last4,
    required this.expiry,
    required this.network,
    required this.gradient,
    required this.balance,
    required this.spendLimit,
    required this.spentThisMonth,
    this.isVirtual = false,
    this.isFrozen = false,
  });

  final String id;
  final String holder;
  final String last4;
  final String expiry;
  final String network;
  final List<Color> gradient;
  final double balance;
  final double spendLimit;
  final double spentThisMonth;
  final bool isVirtual;
  final bool isFrozen;

  BankCard copyWith({bool? isFrozen}) => BankCard(
        id: id,
        holder: holder,
        last4: last4,
        expiry: expiry,
        network: network,
        gradient: gradient,
        balance: balance,
        spendLimit: spendLimit,
        spentThisMonth: spentThisMonth,
        isVirtual: isVirtual,
        isFrozen: isFrozen ?? this.isFrozen,
      );
}
