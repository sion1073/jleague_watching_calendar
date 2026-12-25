import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/match_queries.dart';
import '../models/season.dart';
import '../navigation.dart';
import '../services/app_settings.dart';
import '../services/season_store.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/match_card.dart';
import '../widgets/panels.dart';
import '../widgets/stats_panel.dart';
import '../widgets/team_emblem_widget.dart';

/// チーム詳細：次の試合 → その後の予定 → 最近の試合
class TeamDetailScreen extends StatelessWidget {
  final String teamName;

  const TeamDetailScreen({super.key, required this.teamName});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final seasons = SeasonStore.of(context).seasons;
    final path = teamPath(teamName);
    final entries = visibleEntries(
      allEntries(seasons),
      includeStreaming: settings.includeStreaming,
    ).where((e) => e.match.myClub == teamName).toList();
    final stats = MatchStats.of(entries.map((e) => e.match));
    final form = recentForm(entries);
    final upcoming = upcomingEntries(entries, today: appClock());
    final finished = sortedByDate(
      entries.where((e) => e.match.isFinished),
      ascending: settings.matchSortAscending,
    );
    void open(MatchEntry entry) => openMatch(context, path, entry);

    // 日本代表の試合はシーズン一覧に出ないため、ここから追加・編集する
    final isJapan = teamName == '日本';
    Season? japanSeason;
    for (final season in seasons) {
      if (season.name == japanSeasonName) japanSeason = season;
    }

    return AppPage(
      kicker: 'TEAM',
      showBack: true,
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TeamEmblemWidget(teamName: teamName, size: 60),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          teamName,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (stats.winRate != null)
                          WinRateBar(stats.winRate!, large: true),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StatsContent(stats, showRate: false),
              if (form.isNotEmpty) ...[
                const SizedBox(height: 11),
                Row(
                  children: [
                    const Expanded(child: MetaText('直近5試合（右が最新）')),
                    FormChips(form),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (isJapan) ...[
          PillButton(
            '＋ 試合を追加',
            style: PillStyle.ghost,
            onPressed: () => context.go('$path/new-match'),
          ),
          const SizedBox(height: 11),
          if (japanSeason != null) ...[
            PillButton(
              '日本代表シーズンを編集',
              style: PillStyle.ghost,
              onPressed: () =>
                  context.go('$path/edit-season/${japanSeason!.key}'),
            ),
            const SizedBox(height: 11),
          ],
        ],
        if (upcoming.isNotEmpty) ...[
          const SectionLabel('次の試合'),
          MatchCard(upcoming.first, onTap: () => open(upcoming.first)),
        ],
        if (upcoming.length > 1) ...[
          const SectionLabel('その後の予定'),
          UpcomingList(
            entries: upcoming.sublist(1),
            initialCount: 2,
            onTap: open,
          ),
        ],
        const SectionLabel('最近の試合'),
        if (finished.isEmpty)
          const Panel(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 28),
            child: Text('試合がありません', textAlign: TextAlign.center),
          ),
        for (final entry in finished)
          MatchCard(entry, onTap: () => open(entry)),
      ],
    );
  }
}
