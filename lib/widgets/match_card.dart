import 'package:flutter/material.dart';

import '../domain/format.dart';
import '../domain/match_queries.dart';
import '../models/match_result.dart';
import 'badges.dart';
import 'panels.dart';

/// 「試合日 キックオフ時刻 / HOME / スタジアム名」。未入力の項目は省く
String matchInfoLine(MatchResult match) {
  final date = formatDate(match.matchDate);
  return [
    match.kickoffTime == null ? date : '$date ${match.kickoffTime}',
    if (match.homeAway != null) match.homeAway!.name.toUpperCase(),
    if (match.stadium != null) match.stadium!,
  ].join(' / ');
}

/// 試合情報の下の行にシーズン名を付ける
String matchMetaText(MatchEntry entry, {bool showSeason = true}) => [
      matchInfoLine(entry.match),
      if (showSeason) entry.season.name,
    ].join('\n');

/// 対戦カード（常に My Club を左に置く）
String matchTitle(MatchResult match) =>
    '${match.myClub} vs ${match.opponent}';

/// 観戦タイプのアイコン（スタジアム / 配信）
class ViewingTypeIcon extends StatelessWidget {
  final ViewingType type;

  const ViewingTypeIcon(this.type, {super.key});

  @override
  Widget build(BuildContext context) {
    final stadium = type == ViewingType.stadium;
    return Icon(
      stadium ? Icons.stadium : Icons.tv,
      size: 16,
      // 紺の背景で見えるように、青と紫の明るい色を使う
      color: stadium ? Colors.blue.shade300 : Colors.purple.shade200,
      semanticLabel: viewingTypeLabel(type),
    );
  }
}

/// 一覧に共通の試合の中身（左に日付と対戦、右にスコアとバッジ）
class MatchSummary extends StatelessWidget {
  final MatchEntry entry;
  final String? meta;

  const MatchSummary(this.entry, {super.key, this.meta});

  @override
  Widget build(BuildContext context) {
    final match = entry.match;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 左端に置くとチーム名の幅が狭くなるため、日付の行に並べる
              MetaText(
                meta ?? matchMetaText(entry),
                leading: ViewingTypeIcon(match.viewingType),
              ),
              Text(
                matchTitle(match),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        if (match.outcome != MatchOutcome.tbd && match.score.isNotEmpty) ...[
          Text(
            formatScore(match.score),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
          const SizedBox(width: 8),
        ],
        ResultBadge(match.outcome),
      ],
    );
  }
}

/// 試合カード。タップで試合詳細へ
class MatchCard extends StatelessWidget {
  final MatchEntry entry;
  final String? meta;
  final VoidCallback onTap;

  const MatchCard(this.entry, {super.key, required this.onTap, this.meta});

  @override
  Widget build(BuildContext context) => Panel(
        radius: 16,
        bottomMargin: 9,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        onTap: onTap,
        child: MatchSummary(entry, meta: meta),
      );
}

/// 「今後の予定」などのパネル内の行。3件以上ある分は「すべて見る」で展開する
class UpcomingList extends StatefulWidget {
  final List<MatchEntry> entries;
  final int initialCount;
  final void Function(MatchEntry entry) onTap;

  const UpcomingList({
    super.key,
    required this.entries,
    required this.initialCount,
    required this.onTap,
  });

  @override
  State<UpcomingList> createState() => _UpcomingListState();
}

class _UpcomingListState extends State<UpcomingList> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final hidden = widget.entries.length - widget.initialCount;
    final shown = _showAll
        ? widget.entries
        : widget.entries.take(widget.initialCount);
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: DividedColumn(
        children: [
          for (final entry in shown)
            PanelRow(
              onTap: () => widget.onTap(entry),
              label: MatchSummary(entry),
            ),
          if (hidden > 0)
            PanelRow(
              onTap: () => setState(() => _showAll = !_showAll),
              label: MetaText(_showAll ? '' : 'ほか $hidden試合の予定'),
              trailing: Text(
                _showAll ? '閉じる' : 'すべての予定を見る ›',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9FD0FF),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
