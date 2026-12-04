import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/contact.dart';
import '../../state/dashboard_controller.dart';

/// Bottom sheet with a contact picker and a custom number pad.
class SendMoneySheet extends StatefulWidget {
  const SendMoneySheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<DashboardController>(),
          child: const SendMoneySheet(),
        ),
      );

  @override
  State<SendMoneySheet> createState() => _SendMoneySheetState();
}

class _SendMoneySheetState extends State<SendMoneySheet> {
  Contact? _to;
  String _amount = '';
  bool _sent = false;

  double get _value => double.tryParse(_amount) ?? 0;

  void _press(String key) {
    setState(() {
      if (key == '⌫') {
        if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
        return;
      }
      if (key == '.' && _amount.contains('.')) return;
      if (_amount.contains('.') && _amount.split('.').last.length >= 2) return;
      if (_amount.length >= 7) return;
      _amount = (_amount.isEmpty && key == '.') ? '0.' : _amount + key;
    });
  }

  Future<void> _send() async {
    context.read<DashboardController>().sendMoney(_to!, _value);
    setState(() => _sent = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contacts = context.watch<DashboardController>().contacts;

    return SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _sent
            ? _Success(name: _to!.name, amount: _value)
            : Padding(
                key: const ValueKey('form'),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Send money',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 84,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: contacts.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (_, i) {
                          final ct = contacts[i];
                          final selected = _to == ct;
                          final color =
                              AppColors.categoryPalette[ct.colorIndex];
                          return GestureDetector(
                            onTap: () => setState(() => _to = ct),
                            child: Column(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          selected ? color : Colors.transparent,
                                      width: 2.5,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 24,
                                    backgroundColor:
                                        color.withValues(alpha: 0.18),
                                    child: Text(ct.initials,
                                        style: TextStyle(
                                            color: color,
                                            fontWeight: FontWeight.w800)),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(ct.name,
                                    style: theme.textTheme.labelMedium),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        _amount.isEmpty ? r'$0' : '\$$_amount',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: _amount.isEmpty
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 2.2,
                      children: [
                        for (final k in [
                          '1',
                          '2',
                          '3',
                          '4',
                          '5',
                          '6',
                          '7',
                          '8',
                          '9',
                          '.',
                          '0',
                          '⌫'
                        ])
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _press(k),
                            child: Center(
                              child: Text(k,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w600)),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18)),
                        ),
                        onPressed: _to != null && _value > 0 ? _send : null,
                        child: Text(
                          _to == null
                              ? 'Choose a contact'
                              : 'Send to ${_to!.name}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({required this.name, required this.amount});
  final String name;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      key: const ValueKey('success'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: const CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.accent,
              child: Icon(Icons.check_rounded, color: Colors.white, size: 44),
            ),
          ),
          const SizedBox(height: 20),
          Text('Sent ${Fmt.money(amount)}',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('to $name',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
