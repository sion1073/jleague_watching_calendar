import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'navigation.dart';
import 'screens/home_screen.dart';
import 'screens/match_detail_screen.dart';
import 'screens/match_form_screen.dart';
import 'screens/search_screen.dart';
import 'screens/season_detail_screen.dart';
import 'screens/season_form_screen.dart';
import 'screens/season_list_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/shell_screen.dart';
import 'screens/team_detail_screen.dart';
import 'screens/team_division_screen.dart';
import 'screens/team_list_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/app_settings.dart';
import 'services/season_store.dart';

int? _int(GoRouterState state, String name) =>
    int.tryParse(state.pathParameters[name] ?? '');

Future<bool> _confirmLeave(BuildContext context, GoRouterState state) =>
    formGuard.confirmExit(context, state.matchedLocation);

/// どのタブからも開ける試合詳細と編集。[base] は開いた元の一覧のパス
GoRoute _matchRoute(String Function(GoRouterState state) base) {
  return GoRoute(
    path: 'matches/:mSeason/:mIndex',
    builder: (context, state) => MatchDetailScreen(
      seasonKey: _int(state, 'mSeason'),
      index: _int(state, 'mIndex'),
      listPath: base(state),
    ),
    routes: [
      GoRoute(
        path: 'edit',
        onExit: _confirmLeave,
        builder: (context, state) => MatchFormScreen(
          listPath: base(state),
          editSeasonKey: _int(state, 'mSeason') ?? -1,
          editIndex: _int(state, 'mIndex'),
        ),
      ),
    ],
  );
}

GoRoute _settingsRoute(String path) => GoRoute(
      path: 'settings',
      builder: (context, state) => SettingsScreen(path: path),
      routes: [
        GoRoute(
          path: 'team-divisions',
          builder: (context, state) => const TeamDivisionScreen(),
        ),
      ],
    );

/// [initialLocation] を指定すると、ブラウザの URL より優先してそこを開く
GoRouter createRouter({
  required AppSettings settings,
  required SeasonStore store,
  String? initialLocation,
}) =>
    GoRouter(
      initialLocation: initialLocation,
      overridePlatformDefaultLocation: initialLocation != null,
      redirect: (context, state) {
        final path = state.uri.path;
        final needsWelcome = store.seasons.isEmpty && !settings.startedEmpty;
        if (path == '/' && needsWelcome) return '/welcome';
        if (path == '/welcome' && !needsWelcome) return '/';
        return null;
      },
      onException: (context, state, router) => router.go('/'),
      routes: [
        GoRoute(
          path: '/welcome',
          builder: (context, state) => const WelcomeScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => ShellScreen(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => const HomeScreen(),
                  routes: [
                    _settingsRoute('/settings'),
                    GoRoute(
                      path: 'new-match',
                      onExit: _confirmLeave,
                      builder: (context, state) =>
                          const MatchFormScreen(listPath: ''),
                    ),
                    _matchRoute((state) => ''),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/seasons',
                  builder: (context, state) => const SeasonListScreen(),
                  routes: [
                    _settingsRoute('/seasons/settings'),
                    GoRoute(
                      path: 'new',
                      onExit: _confirmLeave,
                      builder: (context, state) =>
                          const SeasonFormScreen.create(),
                    ),
                    GoRoute(
                      path: ':seasonKey',
                      builder: (context, state) => SeasonDetailScreen(
                        seasonKey: _int(state, 'seasonKey'),
                      ),
                      routes: [
                        GoRoute(
                          path: 'edit',
                          onExit: _confirmLeave,
                          builder: (context, state) => SeasonFormScreen.edit(
                            seasonKey: _int(state, 'seasonKey'),
                            afterDeletePath: '/seasons',
                          ),
                        ),
                        GoRoute(
                          path: 'new-match',
                          onExit: _confirmLeave,
                          builder: (context, state) => MatchFormScreen(
                            listPath:
                                seasonPath(state.pathParameters['seasonKey']),
                            initialSeasonKey: _int(state, 'seasonKey'),
                          ),
                        ),
                        _matchRoute(
                          (state) =>
                              seasonPath(state.pathParameters['seasonKey']),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/teams',
                  builder: (context, state) => const TeamListScreen(),
                  routes: [
                    _settingsRoute('/teams/settings'),
                    GoRoute(
                      path: ':name',
                      builder: (context, state) => TeamDetailScreen(
                        teamName: state.pathParameters['name']!,
                      ),
                      routes: [
                        GoRoute(
                          path: 'new-match',
                          onExit: _confirmLeave,
                          builder: (context, state) => MatchFormScreen(
                            listPath: teamPath(state.pathParameters['name']!),
                            initialMyClub: state.pathParameters['name'],
                          ),
                        ),
                        GoRoute(
                          path: 'edit-season/:seasonKey',
                          onExit: _confirmLeave,
                          builder: (context, state) => SeasonFormScreen.edit(
                            seasonKey: _int(state, 'seasonKey'),
                            afterDeletePath:
                                teamPath(state.pathParameters['name']!),
                          ),
                        ),
                        _matchRoute(
                          (state) => teamPath(state.pathParameters['name']!),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/search',
                  builder: (context, state) => const SearchScreen(),
                  routes: [
                    _settingsRoute('/search/settings'),
                    _matchRoute((state) => '/search'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
