import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/match_result.dart';

/// 試合リストの見出し（対戦カード＋開催日時）を中央揃えの2行で表示するウィジェット
///
/// 1行目: HOMEチーム vs アウェイチーム
/// 2行目: yyyy/MM/dd HH:mm（キックオフ時刻が未入力の場合は日付のみ）
/// 3行目: シーズン名（[seasonName] 指定時のみ）
class MatchCardHeadline extends StatelessWidget {
  final MatchResult match;

  /// HOMEチーム名を表示するか（falseの場合は「vs アウェイチーム」のみ）
  final bool showHomeTeam;

  /// シーズン名（指定した場合のみ3行目に表示）
  final String? seasonName;

  static final DateFormat _dateFormatter = DateFormat('yyyy/MM/dd');

  const MatchCardHeadline({
    super.key,
    required this.match,
    this.showHomeTeam = true,
    this.seasonName,
  });

  @override
  Widget build(BuildContext context) {
    final kickoffTime = match.kickoffTime;
    final dateTimeText = (kickoffTime != null && kickoffTime.isNotEmpty)
        ? '${_dateFormatter.format(match.matchDate)} $kickoffTime'
        : _dateFormatter.format(match.matchDate);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          showHomeTeam
              ? '${match.homeTeam} vs ${match.awayTeam}'
              : 'vs ${match.awayTeam}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          dateTimeText,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
          textAlign: TextAlign.center,
          maxLines: 1,
        ),
        if (seasonName != null && seasonName!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            seasonName!,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
