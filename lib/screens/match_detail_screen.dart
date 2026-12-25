import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/format.dart';
import '../domain/match_queries.dart';
import '../models/match_highlight.dart';
import '../models/match_result.dart';
import '../navigation.dart';
import '../platform/browser.dart';
import '../services/app_settings.dart';
import '../services/season_store.dart';
import '../widgets/app_page.dart';
import '../widgets/badges.dart';
import '../widgets/buttons.dart';
import '../widgets/match_card.dart';
import '../widgets/panels.dart';
import 'not_found_screen.dart';

/// ハイライトとして開く URL
String highlightLink(MatchHighlight highlight) {
  final url = highlight.url.trim();
  // http(s) 以外の文字列は開かず、動画 ID から組み立てる
  if (url.startsWith('https://') || url.startsWith('http://')) return url;
  return 'https://www.youtube.com/watch?v=${highlight.getYouTubeVideoId()}';
}

/// 試合詳細
class MatchDetailScreen extends StatefulWidget {
  final int? seasonKey;

  /// 開いた時点のシーズン内の位置
  final int? index;

  /// 開いた元の一覧のパス
  final String listPath;

  const MatchDetailScreen({
    super.key,
    required this.seasonKey,
    required this.index,
    required this.listPath,
  });

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  /// 表示中の試合。他の画面で試合が増減すると位置がずれるため、本体を覚える
  MatchResult? _match;

  @override
  void didUpdateWidget(MatchDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seasonKey != widget.seasonKey ||
        oldWidget.index != widget.index) {
      _match = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final season = SeasonStore.of(context).seasonByKey(widget.seasonKey);
    final index = widget.index ?? -1;
    if (season != null && index >= 0 && index < season.matches.length) {
      _match ??= season.matches[index];
    }
    final match = _match;
    final position = match == null ? -1 : season?.matches.indexOf(match) ?? -1;
    if (season == null || match == null || position < 0) {
      return const NotFoundScreen('試合が見つかりません');
    }
    final finished = match.outcome != MatchOutcome.tbd;
    final highlight = match.highlight;
    final scorers = match.getSortedGoalScorers();
    final rows = <Widget>[
      if (scorers.isNotEmpty)
        _row(
          '得点者',
          [
            for (final s in scorers)
              '${s.name}${s.minuteScored == null ? '' : ' ${s.minuteScored}′'}'
                  '（${s.team}）',
          ].join('\n'),
        ),
      _row('観戦タイプ', viewingTypeLabel(match.viewingType)),
      if (match.memo.isNotEmpty) _row('メモ', match.memo),
    ];
    final isJapanSeason = season.name == japanSeasonName;
    final hasTeamPage = settings.myClubs.contains(match.myClub) &&
        match.myClub != 'その他';

    return AppPage(
      kicker: 'MATCH DETAIL',
      title: '試合詳細',
      showBack: true,
      children: [
        Panel(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                MetaText(
                  matchInfoLine(match),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '${match.myClub}　vs　${match.opponent}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (finished && match.score.isNotEmpty)
                  Text(
                    formatScore(match.score),
                    style: const TextStyle(
                      fontSize: 54,
                      fontWeight: FontWeight.w900,
                    ),
                  )
                else if (!finished && match.kickoffTime != null)
                  Text(
                    match.kickoffTime!,
                    style: const TextStyle(
                      fontSize: 54,
                      fontWeight: FontWeight.w900,
                    ),
                  )
                else
                  const SizedBox(height: 12),
                ResultBadge(match.outcome),
              ],
            ),
          ),
        ),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: DividedColumn(children: rows),
        ),
        if (highlight != null && highlight.isValidYouTubeUrl()) ...[
          PillButton(
            '公式ハイライトを見る',
            onPressed: () => openExternalUrl(highlightLink(highlight)),
          ),
          const SizedBox(height: 9),
        ],
        PillButton(
          '編集する',
          style: PillStyle.ghost,
          onPressed: () => context.go(
            '${widget.listPath}/matches/${season.key}/$position/edit',
          ),
        ),
        const SizedBox(height: 11),
        const SectionLabel('この試合の所属'),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: DividedColumn(
            children: [
              _link(
                'シーズン',
                season.name,
                isJapanSeason
                    ? null
                    : () => context.go(seasonPath(season.key)),
              ),
              _link(
                'チーム',
                match.myClub,
                hasTeamPage ? () => context.go(teamPath(match.myClub)) : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80,
              child: Text(label, style: const TextStyle(fontSize: 13)),
            ),
            Expanded(child: MetaText(value)),
          ],
        ),
      );

  Widget _link(String label, String value, VoidCallback? onTap) => PanelRow(
        onTap: onTap,
        label: Text(label),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: MetaText(
            onTap == null ? value : '$value ›',
            textAlign: TextAlign.right,
          ),
        ),
      );
}
