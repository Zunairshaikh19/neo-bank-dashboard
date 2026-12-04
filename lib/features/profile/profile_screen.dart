import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/theme_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeCtrl = context.watch<ThemeController>();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Profile',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary,
                  child: Text('ZS',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Zunair Shaikh',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text('Premium member · since 2024',
                          style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('PRO',
                      style: TextStyle(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w800,
                          fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _Group(
            title: 'Preferences',
            children: [
              SwitchListTile(
                secondary: _Icon(Icons.dark_mode_rounded, AppColors.primary),
                title: const Text('Dark mode'),
                subtitle: const Text('Easy on the eyes at night'),
                value: themeCtrl.isDark,
                onChanged: themeCtrl.setDark,
              ),
              _tile(Icons.notifications_rounded, AppColors.warning,
                  'Notifications', 'Payments, insights'),
              _tile(
                  Icons.language_rounded, AppColors.accent, 'Currency', 'USD'),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            title: 'Security',
            children: [
              _tile(Icons.fingerprint_rounded, AppColors.primary,
                  'Biometric login', 'Enabled'),
              _tile(Icons.lock_rounded, AppColors.danger, 'Change PIN', null),
              _tile(Icons.devices_rounded, AppColors.categoryPalette[4],
                  'Trusted devices', '2 devices'),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            title: 'Support',
            children: [
              _tile(Icons.help_rounded, AppColors.categoryPalette[5],
                  'Help center', null),
              _tile(Icons.logout_rounded, AppColors.danger, 'Log out', null),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, Color color, String title, String? subtitle) =>
      ListTile(
        leading: _Icon(icon, color),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () {},
      );
}

class _Icon extends StatelessWidget {
  const _Icon(this.icon, this.color);
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      );
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title,
              style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700)),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}
