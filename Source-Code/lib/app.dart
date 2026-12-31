import 'package:material_ui/material_ui.dart';

import 'providers/app_state.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';
import 'widgets/state_views.dart';

class PicoraApp extends StatefulWidget {
  const PicoraApp({super.key, this.state});

  final AppState? state;

  @override
  State<PicoraApp> createState() => _PicoraAppState();
}

class _PicoraAppState extends State<PicoraApp> {
  late final AppState _state;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _state = widget.state ?? AppState();
    if (_state.isInitializing) {
      _state.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          if (_state.isInitializing) {
            return MaterialApp(
              title: 'Picora',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: _state.themeMode,
              home: Scaffold(
                body: LoadingStateView(message: _state.tr('loading')),
              ),
            );
          }

          if (_state.initError != null) {
            return MaterialApp(
              title: 'Picora',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: _state.themeMode,
              home: Scaffold(
                body: ErrorStateView(
                  title: _state.tr('errorTitle'),
                  message: _state.initError!,
                  retryLabel: _state.tr('retry'),
                  onRetry: _state.initialize,
                ),
              ),
            );
          }

          return MaterialApp(
            title: 'Picora — Cultural & Heritage',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _state.themeMode,
            initialRoute: AppRoutes.home,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          );
        },
      ),
    );
  }
}
