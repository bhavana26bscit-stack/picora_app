import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/state_views.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editNameDialog(BuildContext context, AppState state, String currentName) async {
    final ctrl = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.tr('editName')),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            decoration: InputDecoration(labelText: state.tr('fullName')),
            validator: AuthService.validateName,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'))),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final res = await state.updateProfileName(ctrl.text);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res.success ? 'Display name updated.' : (res.error ?? 'Failed'))),
                );
              }
            },
            child: Text(state.tr('save')),
          ),
        ],
      ),
    );
  }

  Future<void> _changePasswordDialog(BuildContext context, AppState state) async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.tr('changePassword')),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: currentCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Current Password'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: newCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password'),
                validator: AuthService.validatePassword,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: confirmCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm New Password'),
                validator: (v) => v != newCtrl.text ? 'Passwords do not match.' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'))),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final res = await state.changePassword(
                currentPassword: currentCtrl.text,
                newPassword: newCtrl.text,
                confirmPassword: confirmCtrl.text,
              );
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res.success ? 'Password updated securely.' : (res.error ?? 'Failed'))),
                );
              }
            },
            child: Text(state.tr('save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final scheme = Theme.of(context).colorScheme;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(state.tr('profile'))),
        body: EmptyStateView(
          icon: Icons.person_outline_rounded,
          title: 'Sign in to view your profile',
          message: 'Track quiz scores, learning progress, and saved discoveries with a local account.',
          actionLabel: state.tr('signIn'),
          onAction: () => Navigator.of(context).pushReplacementNamed(AppRoutes.signIn),
        ),
      );
    }

    final totalLessons = state.repository.allLessons.length;
    final lessonProgress = totalLessons == 0 ? 0.0 : state.completedLessonIds.length / totalLessons;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('profile')),
        actions: [
          IconButton(
            tooltip: state.tr('settings'),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Profile Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1D4ED8), Color(0xFF0EA5E9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.white,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                      Text(user.email, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          state.learnerRank,
                          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Stats Grid
          Row(
            children: [
              Expanded(child: _ProfileStatCard(label: 'Saved', value: '${state.totalSavedCount}', icon: Icons.bookmark_rounded)),
              const SizedBox(width: 10),
              Expanded(child: _ProfileStatCard(label: 'Quizzes', value: '${state.quizHistory.length}', icon: Icons.quiz_rounded)),
              const SizedBox(width: 10),
              Expanded(child: _ProfileStatCard(label: 'Best', value: '${state.bestQuizPercentage}%', icon: Icons.emoji_events_rounded)),
            ],
          ),
          const SizedBox(height: 16),

          // Learning Progress
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Learning Progress', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(
                        '${state.completedLessonIds.length} / $totalLessons lessons',
                        style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: lessonProgress, minHeight: 8),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Account Management
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(state.tr('editName')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _editNameDialog(context, state, user.name),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.password_rounded),
                  title: Text(state.tr('changePassword')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _changePasswordDialog(context, state),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bookmark_border_rounded),
                  title: Text(state.tr('savedTitle')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    state.setTab(4);
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(state.tr('settings')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.settings),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Logout & Delete
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(state.tr('logout')),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('cancel'))),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(state.tr('logout'))),
                  ],
                ),
              );
              if (ok == true) {
                await state.logout();
                if (context.mounted) {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                }
              }
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(state.tr('logout')),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(state.tr('deleteAccount')),
                  content: const Text('This permanently removes your local account profile. Continue?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('cancel'))),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                await state.deleteAccount();
                if (context.mounted) {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                }
              }
            },
            child: Text(state.tr('deleteAccount'), style: TextStyle(color: scheme.error)),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Icon(icon, color: scheme.primary, size: 22),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text(label, style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
