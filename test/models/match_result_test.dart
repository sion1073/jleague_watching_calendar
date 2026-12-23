import 'package:flutter_test/flutter_test.dart';
import 'package:jleague_watching_calendar/models/match_result.dart';

void main() {
  group('MatchResult kickoffTime', () {
    Map<String, dynamic> baseJson() => {
          'matchDate': '2026-03-01T00:00:00.000',
          'myClub': '日本',
          'opponent': 'スペイン',
        };

    test('キックオフ時刻はデフォルトでnull', () {
      final match = MatchResult(
        matchDate: DateTime(2026, 3, 1),
        myClub: 'A',
        opponent: 'B',
      );
      expect(match.kickoffTime, isNull);
    });

    test('JSONに時刻がない旧データはnullで読み込める', () {
      final match = MatchResult.fromJson(baseJson());
      expect(match.kickoffTime, isNull);
    });

    test('JSONの往復で時刻が保持される', () {
      final match = MatchResult.fromJson({...baseJson(), 'kickoffTime': '19:30'});
      expect(match.kickoffTime, '19:30');
      expect(MatchResult.fromJson(match.toJson()).kickoffTime, '19:30');
    });

    test('不正な時刻・空文字はnullになる', () {
      expect(MatchResult.fromJson({...baseJson(), 'kickoffTime': ''}).kickoffTime, isNull);
      expect(MatchResult.fromJson({...baseJson(), 'kickoffTime': '25:00'}).kickoffTime, isNull);
      expect(MatchResult.fromJson({...baseJson(), 'kickoffTime': 'abc'}).kickoffTime, isNull);
    });

    test('1桁の時は0埋めされる', () {
      expect(MatchResult.fromJson({...baseJson(), 'kickoffTime': '9:05'}).kickoffTime, '09:05');
    });
  });

  group('MatchResult homeAway / stadium', () {
    Map<String, dynamic> baseJson() => {
          'matchDate': '2026-03-01T00:00:00.000',
          'myClub': '日本',
          'opponent': 'スペイン',
        };

    test('HOME/AWAYとスタジアムはデフォルトでnull', () {
      final match = MatchResult(
        matchDate: DateTime(2026, 3, 1),
        myClub: 'A',
        opponent: 'B',
      );
      expect(match.homeAway, isNull);
      expect(match.stadium, isNull);
    });

    test('JSONに項目がない旧データはnullで読み込める', () {
      final match = MatchResult.fromJson(baseJson());
      expect(match.homeAway, isNull);
      expect(match.stadium, isNull);
    });

    test('JSONの往復でHOME/AWAYとスタジアムが保持される', () {
      final home = MatchResult.fromJson(
          {...baseJson(), 'homeAway': 'home', 'stadium': '国立競技場'});
      expect(home.homeAway, HomeAway.home);
      expect(home.stadium, '国立競技場');
      final restored = MatchResult.fromJson(home.toJson());
      expect(restored.homeAway, HomeAway.home);
      expect(restored.stadium, '国立競技場');

      final away = MatchResult.fromJson({...baseJson(), 'homeAway': 'AWAY'});
      expect(away.homeAway, HomeAway.away);
    });

    test('不正なHOME/AWAY・空のスタジアムはnullになる', () {
      final match = MatchResult.fromJson(
          {...baseJson(), 'homeAway': 'neutral', 'stadium': '  '});
      expect(match.homeAway, isNull);
      expect(match.stadium, isNull);
    });

    test('homeAwayセッターでnullに戻せる', () {
      final match = MatchResult(
        matchDate: DateTime(2026, 3, 1),
        myClub: 'A',
        opponent: 'B',
        homeAwayIndex: HomeAway.away.index,
      );
      expect(match.homeAway, HomeAway.away);
      match.homeAway = null;
      expect(match.homeAwayIndex, isNull);
    });
  });

  group('MatchResult エクスポートのキー名', () {
    test('myClub・opponent・streaming で出力し、読み戻せる', () {
      final match = MatchResult(
        matchDate: DateTime(2026, 3, 1),
        myClub: 'A',
        opponent: 'B',
        viewingTypeIndex: ViewingType.streaming.index,
      );
      final json = match.toJson();
      expect(json['myClub'], 'A');
      expect(json['opponent'], 'B');
      expect(json['viewingType'], 'streaming');

      final restored = MatchResult.fromJson(json);
      expect(restored.myClub, 'A');
      expect(restored.opponent, 'B');
      expect(restored.viewingType, ViewingType.streaming);
    });
  });
}
