import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import 'explorer_screen.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'quiz_screen.dart';
import 'saved_screen.dart';

/// Root persistent navigation shell connecting Home, Explorer, Map, Quiz, and Saved.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final savedCount = state.totalSavedCount;
    final user = state.currentUser;
    final scheme = Theme.of(context).colorScheme;

    const pages = <Widget>[
      HomeScreen(),
      ExplorerScreen(),
      MapScreen(),
      QuizScreen(),
      SavedScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF0EA5E9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Picora', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text(
                    state.tr('appTagline'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: state.tr('settings'),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              tooltip: user != null ? state.tr('profile') : state.tr('signIn'),
              onPressed: () => Navigator.of(context).pushNamed(
                user != null ? AppRoutes.profile : AppRoutes.signIn,
              ),
              icon: user != null
                  ? CircleAvatar(
                      radius: 14,
                      backgroundColor: scheme.primary,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                    )
                  : const Icon(Icons.person_outline_rounded),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: state.currentTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.currentTab,
        onDestinationSelected: state.setTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: state.tr('navHome'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore_rounded),
            label: state.tr('navExplorer'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            selectedIcon: const Icon(Icons.map_rounded),
            label: state.tr('navMap'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.quiz_outlined),
            selectedIcon: const Icon(Icons.quiz_rounded),
            label: state.tr('navQuiz'),
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: savedCount > 0,
              label: Text('$savedCount'),
              child: const Icon(Icons.bookmark_border_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: savedCount > 0,
              label: Text('$savedCount'),
              child: const Icon(Icons.bookmark_rounded),
            ),
            label: state.tr('navSaved'),
          ),
        ],
      ),
    );
  }
}
