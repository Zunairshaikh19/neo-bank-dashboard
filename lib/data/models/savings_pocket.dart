import 'package:flutter/widgets.dart';

class SavingsPocket {
  const SavingsPocket({
    required this.name,
    required this.icon,
    required this.saved,
    required this.target,
  });

  final String name;
  final IconData icon;
  final double saved;
  final double target;

  double get progress => (saved / target).clamp(0, 1).toDouble();
}
