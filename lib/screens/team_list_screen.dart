import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/team_constants.dart';
import '../domain/match_queries.dart';
import '../navigation.dart';
import '../services/app_settings.dart';
import '../services/season_store.dart';
import '../widgets/app_page.dart';
import '../widgets/badges.dart';
import '../widgets/panels.dart';
import '../widgets/stats_panel.dart';
import '../widgets/team_emblem_widget.dart';

/// 所属の表示名（J1 / J2 / J3 / 代表）
String divisionLabel(AppSettings settings, String teamName) {
  final team = teamInfoByName[teamName];
  if (team == null) return 'その他';
  final division = settings.divisionOf(team);
  return division == 'national' ? '代表' : division;
}

/// チーム一覧（My Club に選んだチームを、選択した順に表示する）
class TeamListScreen extends StatelessWidget {
  const TeamListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final entries = visibleEntries(
      allEntries(SeasonStore.of(context).seasons),
      includeStreaming: settings.includeStreaming,
    );
    // 「その他」は個別のチームではないので一覧に出さない
    final clubs = settings.myClubs.where((c) => c != 'その他').toList();

    return AppPage(
      tabIndex: 2,
      kicker: 'TEAMS',
      title: 'チーム',
      trailing: const SettingsButton('/teams/settings'),
      children: [
        for (final club in clubs)
          _teamCard(
            context,
            settings,
            club,
            MatchStats.of(
              entries.where((e) => e.match.myClub == club).map((e) => e.match),
            ),
          ),
      ],
    );
  }

  Widget _teamCard(
    BuildContext context,
    AppSettings settings,
    String club,
    MatchStats stats,
  ) =>
      Panel(
        onTap: () => context.go(teamPath(club)),
        child: Row(
          children: [
            TeamEmblemWidget(teamName: club),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          club,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TagBadge(divisionLabel(settings, club)),
                    ],
                  ),
                  MetaText('観戦 ${stats.total}試合'),
                  if (stats.winRate != null) WinRateBar(stats.winRate!),
                ],
              ),
            ),
          ],
        ),
      );
}
