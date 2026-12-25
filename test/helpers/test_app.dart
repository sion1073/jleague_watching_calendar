import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jleague_watching_calendar/app.dart';
import 'package:jleague_watching_calendar/domain/match_queries.dart';
import 'package:jleague_watching_calendar/main.dart';
import 'package:jleague_watching_calendar/models/match_highlight.dart';
import 'package:jleague_watching_calendar/models/match_result.dart';
import 'package:jleague_watching_calendar/models/season.dart';
import 'package:jleague_watching_calendar/services/app_settings.dart';
import 'package:jleague_watching_calendar/services/season_service.dart';
import 'package:jleague_watching_calendar/services/season_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// テストで「今日」とする日
final testToday = DateTime(2026, 12, 25);

MatchResult match(
  DateTime date, {
  String myClub = 'FC東京',
  String opponent = '浦和レッズ',
  String score = '2-1',
  MatchOutcome outcome = MatchOutcome.win,
  ViewingType viewing = ViewingType.stadium,
  String? kickoff = '14:00',
  MatchHighlight? highlight,
  HomeAway? homeAway,
  String? stadium,
  String memo = '',
}) =>
    MatchResult(
      matchDate: date,
      myClub: myClub,
      opponent: opponent,
      score: outcome == MatchOutcome.tbd ? '' : score,
      outcomeIndex: outcome.index,
      viewingTypeIndex: viewing.index,
      kickoffTime: kickoff,
      highlight: highlight,
      homeAwayIndex: homeAway?.index,
      stadium: stadium,
      memo: memo,
    );

List<Season> sampleSeasons() => [
      Season(
        name: '明治安田J1リーグ 2026/27',
        year: 2027,
        matches: [
          match(DateTime(2026, 12, 5)),
          match(
            DateTime(2026, 12, 12),
            myClub: '鹿島アントラーズ',
            opponent: 'ジェフユナイテッド千葉',
            score: '1-1',
            outcome: MatchOutcome.draw,
          ),
          match(DateTime(2027, 2, 20), outcome: MatchOutcome.tbd),
          match(
            DateTime(2027, 2, 27),
            opponent: '川崎フロンターレ',
            outcome: MatchOutcome.tbd,
          ),
        ],
      ),
      Season(
        name: '北中米ワールドカップ 2026',
        year: 2026,
        matches: [
          match(
            DateTime(2026, 6, 14),
            myClub: 'ブラジル',
            opponent: 'モロッコ',
            outcome: MatchOutcome.watch,
          ),
        ],
      ),
      Season(
        name: japanSeasonName,
        year: 2100,
        matches: [
          match(DateTime(2026, 11, 17), myClub: '日本', opponent: 'ガーナ'),
        ],
      ),
    ];

bool _ready = false;

class TestApp {
  final AppSettings settings;
  final SeasonStore store;

  TestApp(this.settings, this.store);

  List<Season> get seasons => store.seasons;

  Season season(String name) => seasons.firstWhere((s) => s.name == name);
}

/// メモリ上の Box でアプリ全体を起動する
Future<TestApp> pumpApp(
  WidgetTester tester, {
  List<Season>? seasons,
  Map<String, Object> preferences = const {
    'my_clubs': ['FC東京', '鹿島アントラーズ', '日本'],
  },
  Size size = const Size(400, 2400),
}) async {
  if (!_ready) {
    registerHiveAdapters();
    await initializeDateFormatting('ja_JP');
    _ready = true;
  }
  appClock = () => testToday;
  SharedPreferences.setMockInitialValues(preferences);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final service = SeasonService();
  await service.initialize(bytes: Uint8List(0));
  await service.box.addAll(seasons ?? sampleSeasons());
  final settings = AppSettings();
  await settings.load();
  final store = SeasonStore(service);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    store.dispose();
    await Hive.close();
  });

  await tester.pumpWidget(MatchdayApp(settings: settings, store: store));
  await tester.pumpAndSettle();
  return TestApp(settings, store);
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
