import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/result.dart';
import '../data/runner_profile.dart';
import '../data/session_controller.dart';
import '../models/profile_model.dart';
import 'runner_avatar.dart';

class AccountButton extends StatelessWidget {
  const AccountButton({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return IconButton(
      key: const Key('account-menu'),
      tooltip: 'Аккаунт и оформление',
      onPressed: () => showAccountSheet(context),
      icon: CircleAvatar(
        radius: 18,
        backgroundColor: s.primaryContainer,
        child: Icon(Icons.person_outline_rounded, color: s.primary, size: 21),
      ),
    );
  }
}

enum _AccountAction { profile, logout }

Future<void> showAccountSheet(BuildContext context) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final action = await showModalBottomSheet<_AccountAction>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    clipBehavior: Clip.antiAlias,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: Duration(milliseconds: 360),
            reverseDuration: Duration(milliseconds: 260),
          ),
    builder: (_) => const _AccountSheet(),
  );
  if (!context.mounted || action == null) return;
  switch (action) {
    case _AccountAction.profile:
      context.go('/profile');
    case _AccountAction.logout:
      await confirmLogout(context);
  }
}

Future<void> confirmLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Выйти из профиля?'),
      content: const Text(
        'Ты сможешь войти снова. Незавершённые изменения формы не сохранятся.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Остаться'),
        ),
        FilledButton(
          key: const Key('confirm-logout'),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Выйти'),
        ),
      ],
    ),
  );
  if (!context.mounted || confirmed != true) return;
  final result = await context.read<SessionController>().logout();
  if (!context.mounted) return;
  if (result case Err(:final msg)) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  } else {
    context.go('/login');
  }
}

class _AccountSheet extends StatefulWidget {
  const _AccountSheet();
  @override
  State<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<_AccountSheet> {
  String? _error;
  Future<void> _setAppearance(AppAppearance appearance) async {
    final model = context.read<ProfileModel>();
    final profile = model.profile;
    if (profile == null || model.isSaving || profile.appearance == appearance) {
      return;
    }
    setState(() => _error = null);
    final error = await model.save(profile.copyWith(appearance: appearance));
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ProfileModel>();
    final profile = model.profile;
    final t = Theme.of(context);
    final s = t.colorScheme;
    return Material(
      color: s.surface,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .82,
          ),
          child: SingleChildScrollView(
            key: const Key('account-sheet'),
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 24),
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: s.outlineVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                Row(
                  children: [
                    RunnerAvatar(
                      name: profile?.name ?? 'RunBaza',
                      variant: profile?.avatar ?? 0,
                      size: 58,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.name ?? 'Твой аккаунт',
                            style: t.textTheme.titleLarge,
                          ),
                          if (profile != null)
                            Text(
                              profile.email,
                              style: t.textTheme.bodySmall?.copyWith(
                                color: s.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('close-account-sheet'),
                      tooltip: 'Закрыть',
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close_rounded, color: s.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Text('Под твой ритм', style: t.textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Оформление сохраняется в твоём профиле.',
                  style: t.textTheme.bodySmall?.copyWith(
                    color: s.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final largeText =
                        MediaQuery.textScalerOf(context).scale(14) > 21;
                    final width = largeText
                        ? constraints.maxWidth
                        : (constraints.maxWidth - 16) / 3;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (value, label, icon) in [
                          (
                            AppAppearance.light,
                            'Светлая',
                            Icons.light_mode_outlined,
                          ),
                          (
                            AppAppearance.dark,
                            'Тёмная',
                            Icons.dark_mode_outlined,
                          ),
                          (
                            AppAppearance.system,
                            'Авто',
                            Icons.brightness_auto_outlined,
                          ),
                        ])
                          SizedBox(
                            width: width,
                            child: _ThemeChoice(
                              value: value,
                              label: label,
                              icon: icon,
                              selected: profile?.appearance == value,
                              enabled: profile != null && !model.isSaving,
                              onTap: () => _setAppearance(value),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                if (model.isSaving)
                  const LinearProgressIndicator(
                    key: Key('theme-saving'),
                    minHeight: 2,
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _error!,
                      key: const Key('theme-error'),
                      style: TextStyle(color: s.error),
                    ),
                  ),
                if (profile == null)
                  Text(
                    model.error ?? 'Загружаем профиль...',
                    style: t.textTheme.bodySmall,
                  ),
                const SizedBox(height: 18),
                ListTile(
                  key: const Key('sheet-profile'),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: Icon(Icons.badge_outlined, color: s.primary),
                  title: const Text('Мой профиль'),
                  subtitle: const Text('Данные, темп и цель на сезон'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.pop(context, _AccountAction.profile),
                ),
                const Divider(),
                ListTile(
                  key: const Key('sheet-logout'),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: Icon(Icons.logout_rounded, color: s.error),
                  title: Text(
                    'Выйти из профиля',
                    style: TextStyle(color: s.error),
                  ),
                  onTap: model.isSaving
                      ? null
                      : () => Navigator.pop(context, _AccountAction.logout),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.value,
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });
  final AppAppearance value;
  final String label;
  final IconData icon;
  final bool selected, enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: selected ? s.primaryContainer : s.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? s.primary : s.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('sheet-theme-${value.name}'),
            borderRadius: BorderRadius.circular(20),
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? Icons.check_circle_rounded : icon,
                    size: 27,
                    color: s.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: s.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
