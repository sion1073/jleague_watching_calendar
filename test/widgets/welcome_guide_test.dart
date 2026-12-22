import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jleague_watching_calendar/widgets/welcome_guide.dart';

Future<void> pumpGuide(
  WidgetTester tester, {
  VoidCallback? onRegister,
  Size size = const Size(360, 640),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: WelcomeGuide(onRegisterPressed: onRegister ?? () {}),
      ),
    ),
  );
}

void main() {
  testWidgets('使い方とローカル保存の案内が表示される', (tester) async {
    await pumpGuide(tester);

    expect(find.text('J.LEAGUE観戦カレンダーへようこそ'), findsOneWidget);
    expect(find.text('使い方'), findsOneWidget);
    expect(find.textContaining('この端末のブラウザ内にのみ保存'), findsOneWidget);
    expect(find.textContaining('データエクスポート'), findsOneWidget);
    expect(find.text('試合を登録する'), findsOneWidget);
  });

  testWidgets('「試合を登録する」を押すとコールバックが呼ばれる', (tester) async {
    var called = 0;
    await pumpGuide(tester, onRegister: () => called++);

    // 画面外にある場合はスクロールしてから押す
    await tester.ensureVisible(find.text('試合を登録する'));
    await tester.pump();
    await tester.tap(find.text('試合を登録する'));
    expect(called, 1);
  });

  testWidgets('小さい画面でもオーバーフローせずスクロールできる', (tester) async {
    await pumpGuide(tester, size: const Size(320, 480));

    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
