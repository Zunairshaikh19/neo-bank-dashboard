import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/dashboard_controller.dart';
import '../transactions/transactions_screen.dart';
import '../transactions/widgets/transaction_tile.dart';
import 'widgets/balance_card.dart';
import 'widgets/home_header.dart';
import 'widgets/quick_actions.dart';
import 'widgets/savings_pockets.dart';
import 'widgets/section_header.dart';
import 'widgets/spending_snapshot.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    if (c.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final recent = c.transactions.take(5).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const HomeHeader(),
            const SizedBox(height: 20),
            const BalanceCard(),
            const SizedBox(height: 24),
            const QuickActions(),
            const SizedBox(height: 28),
            const SpendingSnapshot(),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Savings pockets'),
            const SizedBox(height: 12),
            const SavingsPockets(),
            const SizedBox(height: 28),
            SectionHeader(
              title: 'Recent activity',
              action: 'See all',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const TransactionsScreen()),
              ),
            ),
            const SizedBox(height: 8),
            for (final t in recent) TransactionTile(transaction: t),
          ],
        ),
      ),
    );
  }
}
