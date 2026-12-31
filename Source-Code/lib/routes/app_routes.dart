import 'package:material_ui/material_ui.dart';

import '../models/heritage_item.dart';
import '../screens/learn_screen.dart';
import '../screens/main_shell.dart';
import '../screens/photo_detail_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/sign_in_screen.dart';
import '../screens/sign_up_screen.dart';
import '../widgets/state_views.dart';

/// Centralized named routing with safe argument validation and fallback error page.
abstract final class AppRoutes {
  static const String home = '/';
  static const String photoDetail = '/photo-detail';
  static const String settings = '/settings';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String profile = '/profile';
  static const String learn = '/learn';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const MainShell(),
        );
      case photoDetail:
        final args = routeSettings.arguments;
        if (args is HeritageItem) {
          return MaterialPageRoute<void>(
            settings: routeSettings,
            builder: (_) => PhotoDetailScreen(item: args),
          );
        }
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Photo Detail')),
            body: ErrorStateView(
              title: 'Heritage item not found',
              message: 'This heritage photograph could not be opened.',
              retryLabel: 'Go Home',
              onRetry: () => Navigator.of(context).popUntil((r) => r.isFirst),
            ),
          ),
        );
      case settings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SettingsScreen(),
        );
      case signIn:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SignInScreen(),
        );
      case signUp:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SignUpScreen(),
        );
      case profile:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const ProfileScreen(),
        );
      case learn:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const LearnScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Picora')),
            body: ErrorStateView(
              title: 'Page not found',
              message: 'The requested route (${routeSettings.name}) does not exist.',
              retryLabel: 'Back to Home',
              onRetry: () => Navigator.of(context).pushNamedAndRemoveUntil(home, (_) => false),
            ),
          ),
        );
    }
  }
}
