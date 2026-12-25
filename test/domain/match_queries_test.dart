import 'package:flutter_test/flutter_test.dart';
import 'package:jleague_watching_calendar/constants/team_constants.dart';
import 'package:jleague_watching_calendar/domain/match_queries.dart';
import 'package:jleague_watching_calendar/models/match_result.dart';
import 'package:jleague_watching_calendar/models/season.dart';

import '../helpers/test_app.dart';

void main() {
  test('「観戦」は総観戦数に含め、勝率の分母には含めない', () {
    final stats = MatchStats.of([
      match(DateTime(2026, 1, 1), outcome: MatchOutcome.win),
      match(DateTime(2026, 1, 2), outcome: MatchOutcome.lose),
      match(DateTime(2026, 1, 3), outcome: MatchOutcome.watch),
      match(DateTime(2026, 1, 4), outcome: MatchOutcome.tbd),
    ]);
    expect(stats.total, 3);
    expect(stats.watches, 1);
    expect(stats.winRate, 0.5);
    expect(MatchStats.of(const []).winRate, isNull);
  });

  test('予定は今日以降の未定だけを近い順に返す', () {
    final season = Season(name: 's', year: 2026, matches: [
      match(DateTime(2027, 1, 10), outcome: MatchOutcome.tbd),
      match(DateTime(2026, 12, 24), outcome: MatchOutcome.tbd),
      match(testToday, outcome: MatchOutcome.tbd, kickoff: null),
      match(testToday, outcome: MatchOutcome.tbd, kickoff: '14:00'),
    ]);
    final result = upcomingEntries(allEntries([season]), today: testToday);
    expect(
      result.map((e) => (e.match.matchDate, e.match.kickoffTime)),
      [
        (testToday, '14:00'),
        (testToday, null),
        (DateTime(2027, 1, 10), '14:00'),
      ],
    );
  });

  test('シーズンから追加する時の日付は、期間から外れていれば期間の端', () {
    final season = Season(name: 's', year: 2025, matches: [
      match(DateTime(2025, 2, 22)),
      match(DateTime(2025, 12, 6)),
    ]);
    expect(defaultMatchDate(season, testToday), DateTime(2025, 12, 6));
    expect(
      defaultMatchDate(season, DateTime(2025, 12, 20)),
      DateTime(2025, 12, 20),
    );
  });

  test('すべてのクラブが地理順の定義に含まれる', () {
    final order = [
      for (final t in allTeamInfoList)
        if (t.division != 'national') t,
    ]..sort(compareNorthToSouth);
    expect(order.first.name, '北海道コンサドーレ札幌');
    expect(order.last.name, 'FC琉球');
  });
}
