import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/team_constants.dart';

/// アプリの設定を管理するサービス
class PreferencesService {
  static const String _keyIncludeStreaming = 'include_streaming';
  static const String _keyMyClubs = 'my_clubs';
  static const String _keyMatchSortAscending = 'match_sort_ascending';
  static const String _keySelectedLeagues = 'selected_leagues';
  static const String _keyTeamDivisionOverrides = 'team_division_overrides';
  static const String _keyStartedEmpty = 'started_empty';

  /// 歓迎画面で「空の状態で始める」を選んだかどうか
  Future<bool> getStartedEmpty() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyStartedEmpty) ?? false;
  }

  Future<void> setStartedEmpty(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyStartedEmpty, value);
  }

  /// 配信視聴を含めるかどうか
  Future<bool> getIncludeStreaming() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIncludeStreaming) ?? false; // デフォルトはfalse
  }

  /// 配信視聴を含めるかどうかを設定
  Future<void> setIncludeStreaming(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIncludeStreaming, value);
  }

  /// 試合リストを昇順にするかどうか（trueで昇順、falseで降順）
  Future<bool> getMatchSortAscending() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyMatchSortAscending) ?? false; // デフォルトは降順
  }

  /// 試合リストのソート順を設定
  Future<void> setMatchSortAscending(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMatchSortAscending, value);
  }

  /// My Clubのリストを取得
  Future<List<String>> getMyClubs() async {
    final prefs = await SharedPreferences.getInstance();
    final teams = prefs.getStringList(_keyMyClubs);
    // デフォルトは defaultMyClubs（日本代表）
    return teams ?? List<String>.from(defaultMyClubs);
  }

  /// My Clubのリストを設定
  Future<void> setMyClubs(List<String> teams) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyMyClubs, teams);
  }

  /// 選択リーグのリストを取得（'j1', 'j2', 'j3'）
  Future<List<String>> getSelectedLeagues() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keySelectedLeagues) ?? ['j1', 'j2', 'j3'];
  }

  /// 選択リーグのリストを設定
  Future<void> setSelectedLeagues(List<String> leagues) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keySelectedLeagues, leagues);
  }

  /// チームの所属リーグの上書き設定を取得（チーム名 → 'J1' | 'J2' | 'J3'）
  ///
  /// シーズン終了後の昇降格をアプリ上で反映するための設定。
  /// 未設定のチームは [allTeamInfoList] のデフォルトの所属リーグになる。
  Future<Map<String, String>> getTeamDivisionOverrides() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyTeamDivisionOverrides);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.key is String &&
              entry.value is String &&
              selectableDivisions.contains(entry.value))
            entry.key as String: entry.value as String,
      };
    } catch (_) {
      // 壊れたデータはデフォルトにフォールバック
      return {};
    }
  }

  /// チームの所属リーグの上書き設定を保存
  Future<void> setTeamDivisionOverrides(Map<String, String> overrides) async {
    final prefs = await SharedPreferences.getInstance();
    if (overrides.isEmpty) {
      await prefs.remove(_keyTeamDivisionOverrides);
    } else {
      await prefs.setString(_keyTeamDivisionOverrides, jsonEncode(overrides));
    }
  }
}
