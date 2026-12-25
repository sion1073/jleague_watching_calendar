import 'package:intl/intl.dart';

import '../models/match_result.dart';

/// 2026年12月19日(土)。全角の括弧は前後が空いて見えるので半角にする
String formatDate(DateTime date) =>
    DateFormat('yyyy年M月d日(E)', 'ja_JP').format(date);

/// 「3-2」を表示用の「3–2」にする
String formatScore(String score) => score.replaceAll('-', '–');

String formatWinRate(double? rate) =>
    rate == null ? '—' : '${(rate * 100).round()}%';

String viewingTypeLabel(ViewingType type) => switch (type) {
      ViewingType.stadium => 'スタジアム',
      ViewingType.streaming => '配信',
    };

/// 検索条件・入力欄で使う勝敗の表記
String outcomeLabel(MatchOutcome outcome) => switch (outcome) {
      MatchOutcome.win => '勝利',
      MatchOutcome.lose => '敗北',
      MatchOutcome.draw => '引き分け',
      MatchOutcome.watch => '観戦',
      MatchOutcome.tbd => '予定',
    };
