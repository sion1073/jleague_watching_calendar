import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jleague_watching_calendar/screens/team_division_screen.dart';
import 'package:jleague_watching_calendar/services/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppSettings> pumpScreen(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  // 60チームすべてが描画される縦長のスマホ幅（ListView の遅延描画対策）
  tester.view.physicalSize = const Size(360 * 3, 6000 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final settings = AppSettings();
  await settings.load();
  await tester.pumpWidget(
    AppSettingsScope(
      settings: settings,
      child: const MaterialApp(home: TeamDivisionScreen()),
    ),
  );
  return settings;
}

void main() {
  testWidgets('スマホ幅でもオーバーフローせず、J1/J2/J3の見出しが表示される', (tester) async {
    await pumpScreen(tester);
    expect(find.text('J1（20チーム）'), findsOneWidget);
    expect(find.text('J2（20チーム）'), findsOneWidget);
    expect(find.text('J3（20チーム）'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('メニューから所属リーグを変更するとセクション間を移動する', (tester) async {
    final settings = await pumpScreen(tester);

    // J1の先頭チーム（鹿島アントラーズ）をJ2へ
    await tester.tap(find.byTooltip('所属リーグを変更').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckedPopupMenuItem<String>, 'J2'));
    await tester.pumpAndSettle();

    expect(find.text('J1（19チーム）'), findsOneWidget);
    expect(find.text('J2（21チーム）'), findsOneWidget);
    expect(find.textContaining('初期:'), findsNothing);
    expect(settings.teamDivisionOverrides, {'鹿島アントラーズ': 'J2'});
  });

  testWidgets('初期状態に戻すと元のセクションに戻る', (tester) async {
    final settings = await pumpScreen(tester);
    await tester.tap(find.byTooltip('所属リーグを変更').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckedPopupMenuItem<String>, 'J3'));
    await tester.pumpAndSettle();
    expect(settings.teamDivisionOverrides, isNotEmpty);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('初期状態に戻す'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('戻す'));
    await tester.pumpAndSettle();

    expect(settings.teamDivisionOverrides, isEmpty);
    expect(find.text('J1（20チーム）'), findsOneWidget);
  });
}
