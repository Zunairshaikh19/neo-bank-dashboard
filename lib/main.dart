import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/repositories/bank_repository.dart';
import 'state/dashboard_controller.dart';
import 'state/theme_controller.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(
          create: (_) => DashboardController(MockBankRepository())..load(),
        ),
      ],
      child: const NovaBankApp(),
    ),
  );
}
