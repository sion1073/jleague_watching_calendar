import 'package:flutter_test/flutter_test.dart';
import 'package:jleague_watching_calendar/constants/team_constants.dart';
import 'package:jleague_watching_calendar/services/app_settings.dart';
import 'package:jleague_watching_calendar/services/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

TeamInfo team(String name) => teamInfoByName[name]!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('effectiveDivision', () {
    test('上書きがなければデフォルトの division', () {
      expect(effectiveDivision(team('浦和レッズ'), {}), 'J1');
    });

    test('上書きがあれば上書きの division', () {
      expect(effectiveDivision(team('浦和レッズ'), {'浦和レッズ': 'J2'}), 'J2');
    });

    test('不正な値は無視してデフォルトに戻る', () {
      expect(effectiveDivision(team('浦和レッズ'), {'浦和レッズ': 'J9'}), 'J1');
    });

    test('日本代表は上書きされない', () {
      expect(effectiveDivision(team('日本'), {'日本': 'J1'}), 'national');
    });
  });

  group('PreferencesService', () {
    test('未保存なら空マップ', () async {
      expect(await PreferencesService().getTeamDivisionOverrides(), isEmpty);
    });

    test('保存した上書きを読み出せる', () async {
      final service = PreferencesService();
      await service.setTeamDivisionOverrides({'浦和レッズ': 'J2'});
      expect(await service.getTeamDivisionOverrides(), {'浦和レッズ': 'J2'});
    });

    test('空マップを保存するとキーが削除される', () async {
      final service = PreferencesService();
      await service.setTeamDivisionOverrides({'浦和レッズ': 'J2'});
      await service.setTeamDivisionOverrides({});
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('team_division_overrides'), isFalse);
    });

    test('壊れたデータ・不正な division は読み捨てる', () async {
      SharedPreferences.setMockInitialValues({'team_division_overrides': 'not json'});
      expect(await PreferencesService().getTeamDivisionOverrides(), isEmpty);

      SharedPreferences.setMockInitialValues({
        'team_division_overrides': '{"浦和レッズ":"J2","柏レイソル":"J9"}',
      });
      expect(await PreferencesService().getTeamDivisionOverrides(), {'浦和レッズ': 'J2'});
    });
  });

  group('AppSettings 昇降格', () {
    test('降格・昇格がセクション単位の所属に反映される', () async {
      final settings = AppSettings();
      await settings.load();
      final j1Before = settings.teamsInDivision('J1').length;
      final j2Before = settings.teamsInDivision('J2').length;

      await settings.setTeamDivision(team('浦和レッズ'), 'J2');
      await settings.setTeamDivision(team('横浜FC'), 'J1');

      expect(settings.divisionOf(team('浦和レッズ')), 'J2');
      expect(settings.divisionOf(team('横浜FC')), 'J1');
      expect(settings.teamsInDivision('J1').map((t) => t.name), contains('横浜FC'));
      expect(settings.teamsInDivision('J1').map((t) => t.name), isNot(contains('浦和レッズ')));
      // 入れ替えなので各リーグのチーム数は変わらない
      expect(settings.teamsInDivision('J1').length, j1Before);
      expect(settings.teamsInDivision('J2').length, j2Before);
    });

    test('変更は保存され、次回起動時に復元される', () async {
      final first = AppSettings();
      await first.load();
      await first.setTeamDivision(team('浦和レッズ'), 'J2');

      final second = AppSettings();
      await second.load();
      expect(second.divisionOf(team('浦和レッズ')), 'J2');
    });

    test('デフォルトの所属に戻すと上書きが削除される', () async {
      final settings = AppSettings();
      await settings.load();
      await settings.setTeamDivision(team('浦和レッズ'), 'J2');
      await settings.setTeamDivision(team('浦和レッズ'), 'J1');
      expect(settings.teamDivisionOverrides, isEmpty);
    });

    test('日本代表と不正な division は変更できない', () async {
      final settings = AppSettings();
      await settings.load();
      await settings.setTeamDivision(team('日本'), 'J1');
      await settings.setTeamDivision(team('浦和レッズ'), 'J9');
      expect(settings.teamDivisionOverrides, isEmpty);
    });

    test('resetTeamDivisions で全チームがデフォルトに戻る', () async {
      final settings = AppSettings();
      await settings.load();
      await settings.setTeamDivision(team('浦和レッズ'), 'J2');
      await settings.setTeamDivision(team('横浜FC'), 'J1');
      await settings.resetTeamDivisions();
      expect(settings.teamDivisionOverrides, isEmpty);
      expect(settings.divisionOf(team('浦和レッズ')), 'J1');
      final restored = AppSettings();
      await restored.load();
      expect(restored.teamDivisionOverrides, isEmpty);
    });
  });
}
