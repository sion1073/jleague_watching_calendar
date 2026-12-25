import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_controller.dart';
import 'router.dart';
import 'services/app_settings.dart';
import 'services/season_store.dart';
import 'theme/app_theme.dart';

class MatchdayApp extends StatefulWidget {
  final AppSettings settings;
  final SeasonStore store;

  const MatchdayApp({super.key, required this.settings, required this.store});

  @override
  State<MatchdayApp> createState() => _MatchdayAppState();
}

class _MatchdayAppState extends State<MatchdayApp> {
  late GoRouter _router = createRouter(
    settings: widget.settings,
    store: widget.store,
  );

  void _resetToHome() {
    final old = _router;
    setState(() {
      _router = createRouter(
        settings: widget.settings,
        store: widget.store,
        initialLocation: '/',
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppSettingsScope(
        settings: widget.settings,
        child: SeasonStoreScope(
          store: widget.store,
          child: AppController(
            resetToHome: _resetToHome,
            child: MaterialApp.router(
              title: 'J.LEAGUE観戦カレンダー',
              theme: buildAppTheme(),
              routerConfig: _router,
            ),
          ),
        ),
      );
}
