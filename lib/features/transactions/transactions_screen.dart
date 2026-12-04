import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/transaction.dart';
import '../../state/dashboard_controller.dart';
import 'widgets/transaction_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _query = '';
  TxCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final theme = Theme.of(context);

    final groups = <DateTime, List<Transaction>>{};
    c.groupedTransactions.forEach((day, list) {
      final filtered = list.where((t) {
        final q = _query.toLowerCase();
        final matchesQuery = q.isEmpty ||
            t.title.toLowerCase().contains(q) ||
            t.subtitle.toLowerCase().contains(q);
        return matchesQuery && (_filter == null || t.category == _filter);
      }).toList();
      if (filtered.isNotEmpty) groups[day] = filtered;
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search transactions',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: theme.colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip('All', _filter == null,
                    () => setState(() => _filter = null)),
                for (final cat in TxCategory.values)
                  _chip(cat.label, _filter == cat,
                      () => setState(() => _filter = cat)),
              ],
            ),
          ),
          Expanded(
            child: groups.isEmpty
                ? Center(
                    child: Text('No transactions found',
                        style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant)),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [
                      for (final entry in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 14, bottom: 4),
                          child: Text(Fmt.day(entry.key),
                              style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700)),
                        ),
                        for (final t in entry.value)
                          TransactionTile(transaction: t),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
          showCheckmark: false,
        ),
      );
}
