import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/bank_card.dart';
import '../../state/dashboard_controller.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final _pager = PageController(viewportFraction: 0.88);
  int _page = 0;
  bool _showNumber = false;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final theme = Theme.of(context);
    if (c.loading) return const Center(child: CircularProgressIndicator());
    final card = c.cards[_page];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text('My cards',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'New card',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 210,
            child: PageView.builder(
              controller: _pager,
              itemCount: c.cards.length,
              onPageChanged: (i) => setState(() {
                _page = i;
                _showNumber = false;
              }),
              itemBuilder: (_, i) => AnimatedBuilder(
                animation: _pager,
                builder: (context, child) {
                  var delta = 0.0;
                  if (_pager.position.haveDimensions) {
                    delta = (_pager.page! - i).abs().clamp(0, 1).toDouble();
                  } else {
                    delta = i == _page ? 0 : 1;
                  }
                  return Transform.scale(scale: 1 - delta * 0.08, child: child);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: CardFace(
                      card: c.cards[i], showNumber: _showNumber && i == _page),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < c.cards.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _page
                        ? AppColors.primary
                        : theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Row(
                  children: [
                    _CardAction(
                      icon: card.isFrozen
                          ? Icons.lock_open_rounded
                          : Icons.ac_unit_rounded,
                      label: card.isFrozen ? 'Unfreeze' : 'Freeze',
                      active: card.isFrozen,
                      onTap: () => c.toggleFreeze(card.id),
                    ),
                    const SizedBox(width: 12),
                    _CardAction(
                      icon: _showNumber
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      label: _showNumber ? 'Hide' : 'Details',
                      onTap: () => setState(() => _showNumber = !_showNumber),
                    ),
                    const SizedBox(width: 12),
                    _CardAction(
                        icon: Icons.tune_rounded,
                        label: 'Limits',
                        onTap: () {}),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Monthly limit',
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const Spacer(),
                          Text(
                              '${Fmt.money(card.spentThisMonth)} / ${Fmt.money(card.spendLimit)}',
                              style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TweenAnimationBuilder<double>(
                        key: ValueKey(card.id),
                        tween: Tween(
                            begin: 0,
                            end: card.spentThisMonth / card.spendLimit),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: v,
                            minHeight: 10,
                            color:
                                v > 0.8 ? AppColors.warning : AppColors.primary,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                      const Divider(height: 32),
                      _InfoRow(
                          label: 'Card balance',
                          value: Fmt.money(card.balance)),
                      _InfoRow(
                          label: 'Type',
                          value: card.isVirtual
                              ? 'Virtual card'
                              : 'Physical card'),
                      _InfoRow(label: 'Network', value: card.network),
                      _InfoRow(
                        label: 'Status',
                        value: card.isFrozen ? 'Frozen' : 'Active',
                        valueColor: card.isFrozen
                            ? AppColors.warning
                            : AppColors.accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CardFace extends StatelessWidget {
  const CardFace({super.key, required this.card, this.showNumber = false});

  final BankCard card;
  final bool showNumber;

  @override
  Widget build(BuildContext context) {
    const label =
        TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1);
    const value = TextStyle(
        color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 1);
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: card.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: card.gradient.first.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('nova',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 20)),
                  if (card.isVirtual) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('VIRTUAL',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800)),
                    ),
                  ],
                  const Spacer(),
                  const Icon(Icons.contactless_rounded, color: Colors.white70),
                ],
              ),
              const Spacer(),
              Container(
                width: 40,
                height: 28,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFF7D774), Color(0xFFD4A537)]),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  showNumber
                      ? '4532  8810  7621  ${card.last4}'
                      : Fmt.cardNumber(card.last4),
                  key: ValueKey(showNumber),
                  style: value.copyWith(fontSize: 17, letterSpacing: 2),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CARD HOLDER', style: label),
                      Text(card.holder, style: value.copyWith(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('EXPIRES', style: label),
                      Text(card.expiry, style: value.copyWith(fontSize: 12)),
                    ],
                  ),
                  const Spacer(),
                  Text(card.network,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic)),
                ],
              ),
            ],
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: card.isFrozen ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFBFDBFE).withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Center(
                  child: Icon(Icons.ac_unit_rounded,
                      color: Colors.white, size: 56),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.active = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Material(
        color: active ? AppColors.primary : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icon, color: active ? Colors.white : AppColors.primary),
                const SizedBox(height: 6),
                Text(label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color:
                          active ? Colors.white : theme.colorScheme.onSurface,
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          const Spacer(),
          Text(value,
              style: TextStyle(fontWeight: FontWeight.w700, color: valueColor)),
        ],
      ),
    );
  }
}
