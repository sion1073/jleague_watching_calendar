import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'models/season.dart';
import 'models/match_result.dart';
import 'models/goal_scorer.dart';
import 'models/match_highlight.dart';
import 'screens/home_screen.dart';
import 'services/app_settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hiveの初期化
  await Hive.initFlutter();

  // Hiveアダプターの登録
  Hive.registerAdapter(SeasonAdapter());
  Hive.registerAdapter(MatchResultAdapter());
  Hive.registerAdapter(GoalScorerAdapter());
  Hive.registerAdapter(MatchHighlightAdapter());

  // 日本語ロケールの初期化
  await initializeDateFormatting('ja_JP', null);

  // アプリ設定を読み込む
  final appSettings = AppSettings();
  await appSettings.load();

  runApp(MyApp(appSettings: appSettings));
}

class MyApp extends StatelessWidget {
  final AppSettings appSettings;

  const MyApp({super.key, required this.appSettings});

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      settings: appSettings,
      child: MaterialApp(
        title: 'J.LEAGUE観戦カレンダー',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1976D2), // J.LEAGUEカラー（青）
          ),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
        routes: {
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}
