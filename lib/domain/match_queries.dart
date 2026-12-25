import '../constants/team_constants.dart';
import '../models/match_result.dart';
import '../models/season.dart';

/// 日本代表の試合を入れるシーズン名（シーズン一覧には表示しない）
const String japanSeasonName = '日本代表';

/// 現在時刻（テストで固定するために差し替えられるようにしている）
DateTime Function() appClock = DateTime.now;

/// 試合と、それが属するシーズンの組
class MatchEntry {
  final Season season;
  final MatchResult match;

  const MatchEntry(this.season, this.match);

  /// シーズン内の位置（URL の指定に使う。データに試合IDがないため）
  int get index => season.matches.indexOf(match);
}

List<MatchEntry> allEntries(Iterable<Season> seasons) => [
      for (final season in seasons)
        for (final match in season.matches) MatchEntry(season, match),
    ];

/// 「配信観戦を表示」の設定を適用する
List<MatchEntry> visibleEntries(
  Iterable<MatchEntry> entries, {
  required bool includeStreaming,
}) =>
    entries
        .where((e) =>
            includeStreaming || e.match.viewingType == ViewingType.stadium)
        .toList();

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// 日付 → キックオフ時刻（未入力は後ろ）→ My Club 名の順
int compareChronologically(MatchEntry a, MatchEntry b) {
  final date = dateOnly(a.match.matchDate).compareTo(dateOnly(b.match.matchDate));
  if (date != 0) return date;
  final time = (a.match.kickoffTime ?? '99:99')
      .compareTo(b.match.kickoffTime ?? '99:99');
  if (time != 0) return time;
  return a.match.myClub.compareTo(b.match.myClub);
}

List<MatchEntry> sortedByDate(
  Iterable<MatchEntry> entries, {
  required bool ascending,
}) {
  final sorted = entries.toList()..sort(compareChronologically);
  return ascending ? sorted : sorted.reversed.toList();
}

/// 選択中の My Club の試合かどうか（「その他」は定義にないチーム名すべて）
bool isMyClubMatch(MatchResult match, List<String> myClubs) =>
    myClubs.contains(match.myClub) ||
    (myClubs.contains('その他') && !teamInfoByName.containsKey(match.myClub));

/// これからの予定（未定で、日付が今日以降）を近い順に返す
List<MatchEntry> upcomingEntries(
  Iterable<MatchEntry> entries, {
  required DateTime today,
}) {
  final from = dateOnly(today);
  return entries
      .where((e) =>
          e.match.outcome == MatchOutcome.tbd &&
          !dateOnly(e.match.matchDate).isBefore(from))
      .toList()
    ..sort(compareChronologically);
}

/// 観戦統計
class MatchStats {
  /// 総観戦数（終了した試合。勝敗を付けない「観戦」を含む）
  final int total;
  final int wins;
  final int draws;
  final int losses;

  /// 勝敗を付けない中立の観戦
  final int watches;

  const MatchStats({
    required this.total,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.watches,
  });

  factory MatchStats.of(Iterable<MatchResult> matches) {
    var wins = 0, draws = 0, losses = 0, watches = 0;
    for (final match in matches) {
      switch (match.outcome) {
        case MatchOutcome.win:
          wins++;
        case MatchOutcome.draw:
          draws++;
        case MatchOutcome.lose:
          losses++;
        case MatchOutcome.watch:
          watches++;
        case MatchOutcome.tbd:
          break;
      }
    }
    return MatchStats(
      total: wins + draws + losses + watches,
      wins: wins,
      draws: draws,
      losses: losses,
      watches: watches,
    );
  }

  /// 勝率（「観戦」は分母に含めない）。対象の試合がなければ null
  double? get winRate {
    final ranked = wins + draws + losses;
    return ranked == 0 ? null : wins / ranked;
  }
}

/// 直近の勝敗（古い → 新しいの順）
List<MatchOutcome> recentForm(Iterable<MatchEntry> entries, {int count = 5}) {
  final ranked = entries
      .where((e) => e.match.isCountedInWinRate)
      .toList()
    ..sort(compareChronologically);
  final from = ranked.length > count ? ranked.length - count : 0;
  return [for (final e in ranked.skip(from)) e.match.outcome];
}

// ---------------------------------------------------------------- シーズン

/// 「2026年8月〜12月」形式の期間。試合がなければ空文字
String seasonPeriod(Season season) {
  if (season.matches.isEmpty) return '';
  final dates = season.matches.map((m) => m.matchDate).toList()..sort();
  final first = dates.first;
  final last = dates.last;
  final from = '${first.year}年${first.month}月';
  if (first.year == last.year) {
    return first.month == last.month ? from : '$from〜${last.month}月';
  }
  return '$from〜${last.year}年${last.month}月';
}

/// 並び順に使う日付（最後の試合日。試合がないシーズンはその年の末日）
DateTime seasonSortDate(Season season) {
  if (season.matches.isEmpty) return DateTime(season.year, 12, 31);
  return season.matches
      .map((m) => m.matchDate)
      .reduce((a, b) => a.isAfter(b) ? a : b);
}

/// シーズン一覧に出すシーズン（日本代表を除き、新しい順）
List<Season> listedSeasons(Iterable<Season> seasons) =>
    seasons.where((s) => s.name != japanSeasonName).toList()
      ..sort((a, b) => seasonSortDate(b).compareTo(seasonSortDate(a)));

/// シーズン詳細から試合を追加する時の初期日付
///
/// 今日が登録済みの期間（前後31日を含む）に入れば今日、
/// 外れていれば期間の近い方の端にする。
DateTime defaultMatchDate(Season season, DateTime today) {
  final day = dateOnly(today);
  if (season.matches.isEmpty) return day;
  final dates = season.matches.map((m) => dateOnly(m.matchDate)).toList()
    ..sort();
  const margin = Duration(days: 31);
  if (day.isBefore(dates.first.subtract(margin))) return dates.first;
  if (day.isAfter(dates.last.add(margin))) return dates.last;
  return day;
}

// ---------------------------------------------------------------- 検索

/// 検索条件（null は「すべて」）
class SearchCriteria {
  String keyword = '';
  int? seasonKey;
  String? myClub;
  HomeAway? homeAway;
  String? opponent;
  MatchOutcome? outcome;
  ViewingType? viewingType;

  bool get isEmpty =>
      keyword.trim().isEmpty &&
      seasonKey == null &&
      myClub == null &&
      homeAway == null &&
      opponent == null &&
      outcome == null &&
      viewingType == null;
}

/// 条件に合う試合を新しい順に返す
///
/// キーワードは空白区切りの AND 検索。対象はチーム名・スタジアム・メモ・
/// スコア・得点者名。
List<MatchEntry> searchMatches(
  Iterable<MatchEntry> entries,
  SearchCriteria criteria,
) {
  final terms = criteria.keyword
      .toLowerCase()
      .split(RegExp(r'[\s　]+'))
      .where((t) => t.isNotEmpty)
      .toList();

  bool matches(MatchEntry entry) {
    final match = entry.match;
    if (criteria.seasonKey != null && entry.season.key != criteria.seasonKey) {
      return false;
    }
    if (criteria.myClub != null && match.myClub != criteria.myClub) {
      return false;
    }
    if (criteria.homeAway != null && match.homeAway != criteria.homeAway) {
      return false;
    }
    if (criteria.opponent != null && match.opponent != criteria.opponent) {
      return false;
    }
    if (criteria.outcome != null && match.outcome != criteria.outcome) {
      return false;
    }
    if (criteria.viewingType != null &&
        match.viewingType != criteria.viewingType) {
      return false;
    }
    if (terms.isEmpty) return true;
    final text = [
      match.myClub,
      match.opponent,
      match.stadium ?? '',
      match.memo,
      match.score,
      for (final scorer in match.goalScorers) scorer.name,
    ].join(' ').toLowerCase();
    return terms.every(text.contains);
  }

  return sortedByDate(entries.where(matches), ascending: false);
}
