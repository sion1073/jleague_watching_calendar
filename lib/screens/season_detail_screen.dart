import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/match_queries.dart';
import '../navigation.dart';
import '../services/app_settings.dart';
import '../services/season_store.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/match_card.dart';
import '../widgets/panels.dart';
import '../widgets/stats_panel.dart';
import 'not_found_screen.dart';

/// シーズン詳細・統計
class SeasonDetailScreen extends StatelessWidget {
  final int? seasonKey;

  const SeasonDetailScreen({super.key, required this.seasonKey});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final season = SeasonStore.of(context).seasonByKey(seasonKey);
    if (season == null) return const NotFoundScreen('シーズンが見つかりません');

    final path = seasonPath(season.key);
    final entries = sortedByDate(
      visibleEntries(
        allEntries([season]),
        includeStreaming: settings.includeStreaming,
      ),
      ascending: settings.matchSortAscending,
    );
    final stats = MatchStats.of(entries.map((e) => e.match));

    final list = <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            const Text('試合一覧', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Expanded(
              child: MetaText(
                settings.matchSortAscending ? '古い順' : '新しい順',
              ),
            ),
            LinkButton(
              '＋ 試合を追加',
              onPressed: () => context.go('$path/new-match'),
            ),
          ],
        ),
      ),
      if (entries.isEmpty)
        const Panel(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 28),
          child: Text('試合がありません', textAlign: TextAlign.center),
        ),
      for (final entry in entries)
        MatchCard(
          entry,
          meta: matchMetaText(entry, showSeason: false),
          onTap: () => openMatch(context, path, entry),
        ),
    ];
    // 予定しかないシーズンは統計を出さず、試合一覧を先に置く
    final hasStats = stats.total > 0;

    return AppPage(
      kicker: 'SEASON',
      title: season.name,
      titleSize: 20,
      showBack: true,
      trailing: SmallButton('編集', onPressed: () => context.go('$path/edit')),
      secondary: hasStats ? list : null,
      children: hasStats ? [Panel(child: StatsContent(stats))] : list,
    );
  }
}
