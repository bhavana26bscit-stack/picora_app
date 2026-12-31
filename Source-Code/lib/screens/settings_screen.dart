import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../models/heritage_item.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required Future<void> Function() onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(confirmLabel)),
        ],
      ),
    );
    if (confirmed == true) {
      await onConfirm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final notif = state.notifications;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(state.tr('settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Account Section
          _GroupHeader(title: state.tr('account')),
          Card(
            child: Column(
              children: [
                if (user != null) ...[
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.primary,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                    ),
                    title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(user.email),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.logout_rounded, color: scheme.error),
                    title: Text(state.tr('logout'), style: TextStyle(color: scheme.error, fontWeight: FontWeight.w700)),
                    onTap: () => _confirmAction(
                      context,
                      title: state.tr('logout'),
                      message: 'Are you sure you want to log out of your account?',
                      confirmLabel: state.tr('logout'),
                      onConfirm: () async {
                        await state.logout();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('You have been logged out.')),
                        );
                      },
                    ),
                  ),
                ] else ...[
                  ListTile(
                    leading: Icon(Icons.login_rounded, color: scheme.primary),
                    title: Text(state.tr('signIn'), style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Access your profile & sync progress locally'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.signIn),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.person_add_outlined, color: scheme.primary),
                    title: Text(state.tr('signUp'), style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.signUp),
                  ),
                ],
              ],
            ),
          ),

          // Language Section
          const SizedBox(height: 20),
          _GroupHeader(title: state.tr('language')),
          Card(
            child: RadioGroup<AppLanguage>(
              groupValue: state.language,
              onChanged: (val) {
                if (val != null) state.setLanguage(val);
              },
              child: Column(
                children: AppLanguage.values
                    .map(
                      (lang) => RadioListTile<AppLanguage>(
                        value: lang,
                        title: Text(
                          AppStrings.languageLabel(lang),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),

          // Theme Section
          const SizedBox(height: 20),
          _GroupHeader(title: state.tr('theme')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SegmentedButton<AppThemePreference>(
                segments: [
                  ButtonSegment(
                    value: AppThemePreference.system,
                    icon: const Icon(Icons.brightness_auto_rounded, size: 18),
                    label: Text(state.tr('themeSystem')),
                  ),
                  ButtonSegment(
                    value: AppThemePreference.light,
                    icon: const Icon(Icons.light_mode_rounded, size: 18),
                    label: Text(state.tr('themeLight')),
                  ),
                  ButtonSegment(
                    value: AppThemePreference.dark,
                    icon: const Icon(Icons.dark_mode_rounded, size: 18),
                    label: Text(state.tr('themeDark')),
                  ),
                ],
                selected: {state.themePreference},
                onSelectionChanged: (s) => state.setThemePreference(s.first),
              ),
            ),
          ),

          // Notifications Section
          const SizedBox(height: 20),
          _GroupHeader(title: state.tr('notifications')),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.wb_sunny_outlined),
                  title: Text(state.tr('dailyReminder'), style: const TextStyle(fontWeight: FontWeight.w600)),
                  value: notif.dailyDiscovery,
                  onChanged: (v) => state.updateNotifications(notif.copyWith(dailyDiscovery: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.quiz_outlined),
                  title: Text(state.tr('quizReminder'), style: const TextStyle(fontWeight: FontWeight.w600)),
                  value: notif.quizReminders,
                  onChanged: (v) => state.updateNotifications(notif.copyWith(quizReminders: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: Text(state.tr('soundEffects'), style: const TextStyle(fontWeight: FontWeight.w600)),
                  value: notif.soundEffects,
                  onChanged: (v) => state.updateNotifications(notif.copyWith(soundEffects: v)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.notifications_active_outlined, color: scheme.primary),
                  title: Text(state.tr('testNotification'), style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
                  onTap: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            notif.dailyDiscovery || notif.quizReminders
                                ? 'Picora reminder: Discover today’s Indian heritage highlight!'
                                : 'Notifications are currently muted. Enable a toggle above.',
                          ),
                        ),
                      );
                  },
                ),
              ],
            ),
          ),

          // Data & Progress
          const SizedBox(height: 20),
          _GroupHeader(title: state.tr('dataManagement')),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: Text(state.tr('resetProgress')),
                  subtitle: Text('${state.quizHistory.length} quizzes · ${state.completedLessonIds.length} lessons'),
                  onTap: () => _confirmAction(
                    context,
                    title: state.tr('resetProgress'),
                    message: 'Reset all quiz scores and completed lesson checkmarks?',
                    confirmLabel: 'Reset',
                    onConfirm: () async {
                      await state.resetProgress();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Progress reset.')));
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_sweep_outlined, color: scheme.error),
                  title: Text(state.tr('clearSaved'), style: TextStyle(color: scheme.error)),
                  subtitle: Text('${state.totalSavedCount} saved items'),
                  onTap: () => _confirmAction(
                    context,
                    title: state.tr('clearSaved'),
                    message: 'Remove all saved photos, discoveries, and notes?',
                    confirmLabel: 'Clear All',
                    onConfirm: () async {
                      await state.clearSavedItems();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved items cleared.')));
                    },
                  ),
                ),
              ],
            ),
          ),

          // About
          const SizedBox(height: 20),
          _GroupHeader(title: state.tr('about')),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text(AppConstants.appFullName, style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('Version ${AppConstants.appVersion} · Offline Heritage Archive\nAuthentic Wikimedia Commons photographs included locally.'),
              isThreeLine: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
          color: scheme.primary,
        ),
      ),
    );
  }
}
