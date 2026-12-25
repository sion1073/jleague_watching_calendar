import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'models/goal_scorer.dart';
import 'models/match_highlight.dart';
import 'models/match_result.dart';
import 'models/season.dart';
import 'services/app_settings.dart';
import 'services/season_service.dart';
import 'services/season_store.dart';

void registerHiveAdapters() {
  Hive.registerAdapter(SeasonAdapter());
  Hive.registerAdapter(MatchResultAdapter());
  Hive.registerAdapter(GoalScorerAdapter());
  Hive.registerAdapter(MatchHighlightAdapter());
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  registerHiveAdapters();
  // どの URL で開いても表示できるように、起動時にデータを開く
  final service = SeasonService();
  await service.initialize();

  await initializeDateFormatting('ja_JP', null);

  final settings = AppSettings();
  await settings.load();

  runApp(MatchdayApp(settings: settings, store: SeasonStore(service)));
}
