import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/match_queries.dart';
import '../navigation.dart';
import '../services/app_settings.dart';
import '../services/season_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/match_card.dart';
import '../widgets/panels.dart';
import '../widgets/stats_panel.dart';
import '../widgets/team_emblem_widget.dart';

/// ホーム：次の試合 → 今後の予定 → 観戦統計（全データ）
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final store = SeasonStore.of(context);
    final entries = visibleEntries(
      allEntries(store.seasons),
      includeStreaming: settings.includeStreaming,
    );
    final upcoming = upcomingEntries(
      entries.where((e) => isMyClubMatch(e.match, settings.myClubs)),
      today: appClock(),
    );
    final next = upcoming.isEmpty ? null : upcoming.first;
    final sameDay = next == null
        ? <MatchEntry>[]
        : upcoming
            .skip(1)
            .where((e) =>
                dateOnly(e.match.matchDate) == dateOnly(next.match.matchDate))
            .toList();
    final later =
        next == null ? <MatchEntry>[] : upcoming.skip(1 + sameDay.length).toList();
    void open(MatchEntry entry) => openMatch(context, '', entry);

    return AppPage(
      tabIndex: 0,
      kicker: 'NEXT MATCH',
      title: '次の試合',
      trailing: const SettingsButton('/settings'),
      secondary: [
        const SectionLabel('観戦統計（全データ）'),
        Panel(
          child: StatsContent(MatchStats.of(entries.map((e) => e.match))),
        ),
      ],
      children: [
        if (next == null)
          const Panel(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 28),
            child: Text(
              '次の試合は未登録です',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          )
        else ...[
          _NextMatchPanel(entry: next, onTap: () => open(next)),
          for (final entry in sameDay)
            MatchCard(
              entry,
              meta: '同じ日のもう1試合\n${matchMetaText(entry)}',
              onTap: () => open(entry),
            ),
        ],
        if (later.isNotEmpty) ...[
          const SectionLabel('今後の予定'),
          UpcomingList(entries: later, initialCount: 3, onTap: open),
        ],
        PillButton(
          '＋ 試合を登録する',
          style: PillStyle.ghost,
          onPressed: () => context.go('/new-match'),
        ),
        const SizedBox(height: 11),
      ],
    );
  }
}

class _NextMatchPanel extends StatelessWidget {
  final MatchEntry entry;
  final VoidCallback onTap;

  const _NextMatchPanel({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final match = entry.match;
    Widget team(String name) => Expanded(
          child: Column(
            children: [
              TeamEmblemWidget(teamName: name, size: 60),
              const SizedBox(height: 6),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        );

    return Panel(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetaText(matchMetaText(entry)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              team(match.myClub),
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.kicker,
                  ),
                ),
              ),
              team(match.opponent),
            ],
          ),
        ],
      ),
    );
  }
}
