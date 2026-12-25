import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import '../constants/team_constants.dart';
import 'preferences_service.dart';

/// アプリ全体の設定を保持する ChangeNotifier
///
/// InheritedNotifier でウィジェットツリー上位に配置することで、
/// 設定変更を即座に全画面へ反映させます。
class AppSettings extends ChangeNotifier {
  final _preferencesService = PreferencesService();

  bool _includeStreaming = false;
  bool _matchSortAscending = false;
  List<String> _selectedLeagues = ['j1', 'j2', 'j3'];
  Map<String, String> _teamDivisionOverrides = {};
  List<String> _myClubs = List<String>.from(defaultMyClubs);
  bool _startedEmpty = false;
  bool _isLoaded = false;

  bool get includeStreaming => _includeStreaming;
  bool get matchSortAscending => _matchSortAscending;
  List<String> get selectedLeagues => List.unmodifiable(_selectedLeagues);
  bool get isLoaded => _isLoaded;
  bool get startedEmpty => _startedEmpty;

  /// My Club（並び順がチーム一覧の表示順）
  List<String> get myClubs => List.unmodifiable(_myClubs);
  Map<String, String> get teamDivisionOverrides =>
      Map.unmodifiable(_teamDivisionOverrides);

  /// 上書き設定を考慮した、チームの現在の所属 division（'J1' | 'J2' | 'J3' | 'national'）
  String divisionOf(TeamInfo team) =>
      effectiveDivision(team, _teamDivisionOverrides);

  /// 指定 division に現在所属するチームを、北から南の順で返す
  List<TeamInfo> teamsInDivision(String division) =>
      allTeamInfoList.where((t) => divisionOf(t) == division).toList()
        ..sort(compareNorthToSouth);

  /// SharedPreferences から設定を読み込む（アプリ起動時に一度呼ぶ）
  Future<void> load() async {
    _includeStreaming = await _preferencesService.getIncludeStreaming();
    _matchSortAscending = await _preferencesService.getMatchSortAscending();
    _selectedLeagues = await _preferencesService.getSelectedLeagues();
    _teamDivisionOverrides =
        await _preferencesService.getTeamDivisionOverrides();
    _myClubs = await _preferencesService.getMyClubs();
    _startedEmpty = await _preferencesService.getStartedEmpty();
    _isLoaded = true;
    notifyListeners();
  }

  /// My Club を変更する（1件以上が必須のため、空の指定は無視する）
  Future<void> setMyClubs(List<String> clubs) async {
    if (clubs.isEmpty) return;
    _myClubs = List<String>.from(clubs);
    notifyListeners();
    await _preferencesService.setMyClubs(_myClubs);
  }

  Future<void> setStartedEmpty(bool value) async {
    _startedEmpty = value;
    notifyListeners();
    await _preferencesService.setStartedEmpty(value);
  }

  /// 配信視聴を含める設定を変更
  Future<void> setIncludeStreaming(bool value) async {
    if (_includeStreaming == value) return;
    _includeStreaming = value;
    notifyListeners();
    await _preferencesService.setIncludeStreaming(value);
  }

  /// 試合リストのソート順を変更（true: 昇順、false: 降順）
  Future<void> setMatchSortAscending(bool value) async {
    if (_matchSortAscending == value) return;
    _matchSortAscending = value;
    notifyListeners();
    await _preferencesService.setMatchSortAscending(value);
  }

  /// 選択リーグを変更
  Future<void> setSelectedLeagues(List<String> leagues) async {
    _selectedLeagues = List<String>.from(leagues);
    notifyListeners();
    await _preferencesService.setSelectedLeagues(_selectedLeagues);
  }

  /// チームの所属リーグを変更する（昇降格の反映）
  ///
  /// デフォルトの所属リーグと同じ値に戻した場合は、上書き設定を削除する。
  Future<void> setTeamDivision(TeamInfo team, String division) async {
    if (team.division == 'national' ||
        !selectableDivisions.contains(division)) {
      return;
    }
    final updated = Map<String, String>.from(_teamDivisionOverrides);
    if (division == team.division) {
      updated.remove(team.name);
    } else {
      updated[team.name] = division;
    }
    if (mapEquals(updated, _teamDivisionOverrides)) return;
    _teamDivisionOverrides = updated;
    notifyListeners();
    await _preferencesService.setTeamDivisionOverrides(updated);
  }

  /// すべてのチームの所属リーグをデフォルトに戻す
  Future<void> resetTeamDivisions() async {
    if (_teamDivisionOverrides.isEmpty) return;
    _teamDivisionOverrides = {};
    notifyListeners();
    await _preferencesService.setTeamDivisionOverrides({});
  }

  /// InheritedWidget ツリーから AppSettings を取得する
  static AppSettings of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_AppSettingsScope>()!
        .notifier!;
  }
}

/// AppSettings をウィジェットツリーに提供する InheritedNotifier
class AppSettingsScope extends StatelessWidget {
  final AppSettings settings;
  final Widget child;

  const AppSettingsScope({
    super.key,
    required this.settings,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return _AppSettingsScope(
      notifier: settings,
      child: child,
    );
  }
}

class _AppSettingsScope extends InheritedNotifier<AppSettings> {
  const _AppSettingsScope({
    required super.notifier,
    required super.child,
  });
}
