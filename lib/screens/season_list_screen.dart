import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/match_queries.dart';
import '../models/season.dart';
import '../navigation.dart';
import '../services/app_settings.dart';
import '../services/season_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';
import '../widgets/badges.dart';
import '../widgets/buttons.dart';
import '../widgets/panels.dart';
import '../widgets/stats_panel.dart';

/// シーズン一覧（日本代表は表示しない）
class SeasonListScreen extends StatelessWidget {
  const SeasonListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final seasons = listedSeasons(SeasonStore.of(context).seasons);

    return AppPage(
      tabIndex: 1,
      kicker: 'SEASONS',
      title: 'シーズン',
      trailing: const SettingsButton('/seasons/settings'),
      floatingButton: FloatingActionButton(
        tooltip: 'シーズンを追加',
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        shape: const CircleBorder(),
        onPressed: () => context.go('/seasons/new'),
        child: const Icon(Icons.add),
      ),
      children: [
        if (seasons.isEmpty) ...[
          const Panel(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 28),
            child: Text('シーズンがありません', textAlign: TextAlign.center),
          ),
          PillButton(
            'シーズンを追加',
            onPressed: () => context.go('/seasons/new'),
          ),
        ],
        for (final season in seasons)
          _SeasonCard(season, includeStreaming: settings.includeStreaming),
      ],
    );
  }
}

class _SeasonCard extends StatelessWidget {
  final Season season;
  final bool includeStreaming;

  const _SeasonCard(this.season, {required this.includeStreaming});

  @override
  Widget build(BuildContext context) {
    final entries = visibleEntries(
      allEntries([season]),
      includeStreaming: includeStreaming,
    );
    final stats = MatchStats.of(entries.map((e) => e.match));
    final period = seasonPeriod(season);
    final rate = stats.winRate;

    return Panel(
      onTap: () => context.go(seasonPath(season.key)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  season.name,
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.35,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TagBadge('${entries.length}試合'),
              ),
            ],
          ),
          MetaText(
            [if (period.isNotEmpty) period, '観戦 ${stats.total}試合'].join(' ・ '),
          ),
          if (rate != null) WinRateBar(rate),
        ],
      ),
    );
  }
}
