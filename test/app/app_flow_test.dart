import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:jleague_watching_calendar/models/match_highlight.dart';
import 'package:jleague_watching_calendar/models/match_result.dart';
import 'package:jleague_watching_calendar/models/season.dart';
import 'package:jleague_watching_calendar/widgets/match_card.dart';
import 'package:jleague_watching_calendar/widgets/stats_panel.dart';
import 'package:jleague_watching_calendar/widgets/team_emblem_widget.dart';

import '../helpers/test_app.dart';

const j1 = '明治安田J1リーグ 2026/27';

Finder bottomTab(String label) => find.descendant(
      of: find.byType(Scaffold).first,
      matching: find.widgetWithText(InkWell, label),
    ).last;

Finder field(String hint) => find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == hint,
    );

void main() {
  testWidgets('データがなければ歓迎画面。空で始めるとホームになる', (tester) async {
    await pumpApp(tester, seasons: []);
    expect(find.text('観戦カレンダーへようこそ'), findsOneWidget);
    await tapAndSettle(tester, find.text('空の状態で始める'));
    expect(find.text('次の試合は未登録です'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ホームに次の試合と今後の予定が出る', (tester) async {
    await pumpApp(tester);
    expect(find.text('2027年2月20日(土) 14:00\n$j1'), findsOneWidget);
    expect(find.text('今後の予定'), findsOneWidget);
    expect(find.textContaining('川崎フロンターレ'), findsOneWidget);
    expect(find.text('観戦統計（全データ）'), findsOneWidget);
  });

  testWidgets('配信の予定は、配信観戦を表示しない設定では出ない', (tester) async {
    final seasons = [
      Season(name: j1, year: 2027, matches: [
        match(
          DateTime(2027, 2, 20),
          outcome: MatchOutcome.tbd,
          viewing: ViewingType.streaming,
        ),
      ]),
    ];
    final app = await pumpApp(tester, seasons: seasons);
    expect(find.text('次の試合は未登録です'), findsOneWidget);

    await app.settings.setIncludeStreaming(true);
    await tester.pumpAndSettle();
    expect(find.text('次の試合は未登録です'), findsNothing);
  });

  testWidgets('シーズン一覧は日本代表を出さず、シーズン名をそのまま出す', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('シーズン'));
    expect(find.text(j1), findsOneWidget);
    expect(find.text('北中米ワールドカップ 2026'), findsOneWidget);
    expect(find.text('2026/27'), findsNothing);
    expect(find.text('日本代表'), findsNothing);
  });

  testWidgets('試合情報は「試合日 / HOME / スタジアム名」と改行したシーズン名', (tester) async {
    await pumpApp(tester, seasons: [
      Season(name: j1, year: 2027, matches: [
        match(
          DateTime(2026, 12, 5),
          homeAway: HomeAway.home,
          stadium: '味の素スタジアム',
          memo: 'メモ本文',
          viewing: ViewingType.stadium,
        ),
      ]),
    ]);
    const info = '2026年12月5日(土) 14:00 / HOME / 味の素スタジアム';

    // 検索（ホーム・チーム詳細も同じ表記）はシーズン名を改行して付ける
    await tapAndSettle(tester, bottomTab('検索'));
    // アイコンが文字列の先頭に入るため、部分一致で確認する
    expect(find.textContaining('$info\n$j1'), findsOneWidget);

    // シーズン詳細ではシーズン名を付けない
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.text(j1));
    expect(find.textContaining(info), findsOneWidget);
    expect(find.textContaining('$info\n$j1'), findsNothing);

    // 詳細は試合情報にシーズン名を含めず、観戦タイプを行で出す
    await tapAndSettle(tester, find.byType(MatchCard));
    expect(find.text(info), findsOneWidget);
    expect(find.text('観戦タイプ'), findsOneWidget);
    expect(find.text('スタジアム'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('メモ本文')).textAlign,
      isNot(TextAlign.right),
    );
  });

  testWidgets('チーム詳細の勝率はエンブレムの横に出し、所属と試合数は出さない', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('チーム'));
    expect(find.textContaining('対戦相手との対戦結果'), findsNothing);
    await tapAndSettle(tester, find.text('FC東京').first);
    expect(tester.widget<WinRateBar>(find.byType(WinRateBar)).large, isTrue);
    expect(
      tester.getTopLeft(find.byType(WinRateBar)).dx,
      greaterThan(tester.getTopRight(find.byType(TeamEmblemWidget)).dx),
    );
    expect(find.textContaining('J1 ・'), findsNothing);
    expect(find.textContaining('観戦 '), findsNothing);
    expect(find.text('チーム詳細'), findsNothing);
  });

  testWidgets('試合詳細を開いて戻ると、元の画面に戻る', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.text(j1));
    await tapAndSettle(tester, find.textContaining('FC東京 vs 浦和レッズ').first);
    expect(find.text('試合詳細'), findsOneWidget);
    // 詳細でも下部ナビは消えない
    expect(bottomTab('検索'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('戻る'));
    expect(find.text('試合一覧'), findsOneWidget);
  });

  testWidgets('編集して保存すると詳細へ戻り、内容が更新される', (tester) async {
    final app = await pumpApp(tester, seasons: [
      Season(name: j1, year: 2027, matches: [
        match(
          DateTime(2026, 12, 5),
          highlight: MatchHighlight(
            url: 'https://youtu.be/abcdefghijk',
            title: '独自タイトル',
          ),
        ),
      ]),
    ]);
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.text(j1));
    await tapAndSettle(tester, find.byType(MatchCard));
    expect(find.text('公式ハイライトを見る'), findsOneWidget);
    await tapAndSettle(tester, find.text('編集する'));
    await tapAndSettle(tester, find.text('引き分け'));
    await tapAndSettle(tester, find.text('更新する'));

    expect(find.text('試合詳細'), findsOneWidget);
    expect(find.text('DRAW'), findsOneWidget);
    final saved = app.season(j1).matches.single;
    expect(saved.outcome, MatchOutcome.draw);
    expect(saved.score, '2-1');
    expect(saved.highlight?.title, '独自タイトル');
  });

  testWidgets('シーズンを移して保存すると、移動先の試合の詳細になる', (tester) async {
    final app = await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.text(j1));
    await tapAndSettle(tester, find.textContaining('FC東京 vs 浦和レッズ').last);
    await tapAndSettle(tester, find.text('編集する'));
    await tapAndSettle(tester, find.text(j1).last);
    await tapAndSettle(tester, find.text('北中米ワールドカップ 2026').last);
    await tapAndSettle(tester, find.text('更新する'));

    expect(find.text('試合詳細'), findsOneWidget);
    expect(find.text('FC東京　vs　浦和レッズ'), findsOneWidget);
    expect(app.season(j1).matches, hasLength(3));
    expect(app.season('北中米ワールドカップ 2026').matches, hasLength(2));
  });

  testWidgets('削除すると元の一覧へ戻る', (tester) async {
    final app = await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.text(j1));
    await tapAndSettle(tester, find.byType(MatchCard).first);
    await tapAndSettle(tester, find.text('編集する'));
    await tapAndSettle(tester, find.text('削除'));
    await tapAndSettle(tester, find.widgetWithText(TextButton, '削除'));

    expect(find.text('試合一覧'), findsOneWidget);
    expect(app.season(j1).matches, hasLength(3));
  });

  testWidgets('入力を変えて戻ると確認が出る。タブ切り替えでは入力が残る', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text('＋ 試合を登録する'));
    await tester.enterText(field('スタジアム名'), '味の素スタジアム');
    await tester.pumpAndSettle();

    await tapAndSettle(tester, bottomTab('検索'));
    expect(find.text('入力内容を破棄しますか？'), findsNothing);
    await tapAndSettle(tester, bottomTab('ホーム'));
    expect(find.text('味の素スタジアム'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('戻る'));
    expect(find.text('入力内容を破棄しますか？'), findsOneWidget);
    await tapAndSettle(tester, find.text('キャンセル'));
    expect(find.text('味の素スタジアム'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('戻る'));
    await tapAndSettle(tester, find.text('破棄する'));
    expect(find.text('次の試合'), findsOneWidget);
  });

  testWidgets('何も変えていなければ確認なしで戻る', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text('＋ 試合を登録する'));
    await tapAndSettle(tester, find.byTooltip('戻る'));
    expect(find.text('次の試合'), findsOneWidget);
  });

  testWidgets('ホームから試合を追加できる（得点者つき）', (tester) async {
    final app = await pumpApp(tester);
    await tapAndSettle(tester, find.text('＋ 試合を登録する'));
    await tapAndSettle(tester, find.text('対戦相手を選択'));
    await tapAndSettle(tester, find.text('FC今治').last);
    await tapAndSettle(tester, find.text('＋ 得点者を追加'));
    await tester.enterText(field('選手名'), '選手A');
    await tester.enterText(field('分'), '23');
    await tapAndSettle(tester, find.text('登録する'));

    expect(find.text('次の試合'), findsOneWidget);
    expect(find.text('試合を保存しました'), findsOneWidget);
    final saved = app.season(j1).matches.last;
    expect(saved.opponent, 'FC今治');
    expect(saved.goalScorers.single.team, 'FC東京');
    expect(saved.goalScorers.single.minuteScored, 23);
  });

  testWidgets('シーズンを追加・編集・削除できる', (tester) async {
    final app = await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.byTooltip('シーズンを追加'));
    await tester.enterText(
      field('例: 明治安田J1リーグ 2026/27'),
      '天皇杯 2027',
    );
    await tapAndSettle(tester, find.text('登録する'));
    expect(find.text('天皇杯 2027'), findsOneWidget);

    await tapAndSettle(tester, find.text('天皇杯 2027'));
    await tapAndSettle(tester, find.text('編集'));
    await tester.enterText(
      field('例: 明治安田J1リーグ 2026/27'),
      'ルヴァンカップ 2027',
    );
    await tapAndSettle(tester, find.text('更新する'));
    expect(find.text('ルヴァンカップ 2027'), findsOneWidget);

    await tapAndSettle(tester, find.text('編集'));
    await tapAndSettle(tester, find.text('削除'));
    await tapAndSettle(tester, find.widgetWithText(TextButton, '削除'));
    expect(find.text('ルヴァンカップ 2027'), findsNothing);
    expect(app.seasons, hasLength(3));
  });

  testWidgets('チーム一覧は My Club の順で、詳細から試合詳細へ進める', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('チーム'));
    final tokyo = tester.getTopLeft(find.text('FC東京').first).dy;
    final kashima = tester.getTopLeft(find.text('鹿島アントラーズ')).dy;
    expect(tokyo, lessThan(kashima));

    await tapAndSettle(tester, find.text('鹿島アントラーズ'));
    expect(find.text('TEAM'), findsOneWidget);
    await tapAndSettle(tester, find.byType(MatchCard));
    expect(find.text('試合詳細'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('戻る'));
    expect(find.text('TEAM'), findsOneWidget);
  });

  testWidgets('日本代表はチーム詳細から試合を追加できる', (tester) async {
    final app = await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('チーム'));
    await tapAndSettle(tester, find.text('日本').last);
    await tapAndSettle(tester, find.text('＋ 試合を追加'));
    expect(find.text('日本代表'), findsOneWidget);
    await tapAndSettle(tester, find.text('対戦相手を選択'));
    await tapAndSettle(tester, find.text('その他').last);
    await tester.enterText(
      field('例: パリ・サンジェルマンFC、フランス'),
      'オランダ',
    );
    await tapAndSettle(tester, find.text('登録する'));
    expect(find.text('TEAM'), findsOneWidget);
    expect(app.season('日本代表').matches.last.opponent, 'オランダ');
  });

  testWidgets('検索条件はすぐ反映され、タブを切り替えても残る', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('検索'));
    expect(find.text('6件の結果'), findsOneWidget);

    await tester.enterText(
      field('キーワード（チーム名・スタジアム・メモ）'),
      '鹿島　千葉',
    );
    await tester.pumpAndSettle();
    expect(find.text('1件の結果'), findsOneWidget);

    await tapAndSettle(tester, bottomTab('ホーム'));
    await tapAndSettle(tester, bottomTab('検索'));
    expect(find.text('1件の結果'), findsOneWidget);

    await tapAndSettle(tester, find.text('条件をリセット'));
    await tapAndSettle(tester, find.text('勝敗'));
    await tapAndSettle(tester, find.widgetWithText(InkWell, '観戦').first);
    expect(find.text('1件の結果'), findsOneWidget);
    expect(find.text('観戦 ×'), findsOneWidget);
  });

  testWidgets('選択中のタブをもう一度タップすると最初の画面に戻る', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.text(j1));
    await tapAndSettle(tester, bottomTab('シーズン'));
    expect(find.text('試合一覧'), findsNothing);
    expect(find.text('北中米ワールドカップ 2026'), findsOneWidget);
  });

  testWidgets('設定は開いたタブへ戻る。My Club は1つ以上残る', (tester) async {
    final app = await pumpApp(tester, preferences: {
      'my_clubs': ['FC東京'],
    });
    await tapAndSettle(tester, bottomTab('チーム'));
    await tapAndSettle(tester, find.byTooltip('設定'));
    await tapAndSettle(tester, find.text('FC東京 ×'));
    expect(app.settings.myClubs, ['FC東京']);

    await tapAndSettle(tester, find.textContaining('J1  20クラブ'));
    await tapAndSettle(tester, find.text('浦和レッズ'));
    expect(app.settings.myClubs, ['FC東京', '浦和レッズ']);

    await tapAndSettle(tester, find.text('チームの所属リーグ'));
    expect(find.text('J1リーグ　20チーム'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('戻る'));
    await tapAndSettle(tester, find.byTooltip('戻る'));
    expect(find.text('浦和レッズ'), findsOneWidget);
  });

  testWidgets('別タブで他の試合が削除されても、詳細は同じ試合を表示する', (tester) async {
    final app = await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('チーム'));
    await tapAndSettle(tester, find.text('FC東京').first);
    await tapAndSettle(tester, find.textContaining('川崎フロンターレ'));
    expect(find.text('FC東京　vs　川崎フロンターレ'), findsOneWidget);

    final season = app.season(j1);
    season.matches.removeAt(0);
    await season.save();
    await tester.pumpAndSettle();
    expect(find.text('FC東京　vs　川崎フロンターレ'), findsOneWidget);

    await tapAndSettle(tester, find.text('編集する'));
    await tapAndSettle(tester, find.text('勝ち'));
    await tapAndSettle(tester, find.text('更新する'));
    expect(season.matches.last.opponent, '川崎フロンターレ');
    expect(season.matches.last.outcome, MatchOutcome.win);
    expect(season.matches, hasLength(3));
  });

  testWidgets('編集中に削除された試合は、保存しても復活しない', (tester) async {
    final app = await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.text(j1));
    await tapAndSettle(tester, find.byType(MatchCard).first);
    await tapAndSettle(tester, find.text('編集する'));

    await app.season(j1).delete();
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('更新する'));

    expect(app.seasons, hasLength(2));
    expect(find.textContaining('削除されたため保存できません'), findsOneWidget);
  });

  testWidgets('チーム一覧に勝率の横棒を出す', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, bottomTab('チーム'));
    // FC東京・鹿島・日本の3チーム
    expect(find.byType(WinRateBar), findsNWidgets(3));
  });

  testWidgets('試合カードに観戦タイプのアイコンを出す', (tester) async {
    await pumpApp(
      tester,
      seasons: [
        Season(name: j1, year: 2027, matches: [
          match(DateTime(2026, 12, 5), viewing: ViewingType.stadium),
          match(DateTime(2026, 12, 12), viewing: ViewingType.streaming),
          match(DateTime(2027, 2, 20), outcome: MatchOutcome.tbd),
          match(DateTime(2027, 2, 27), outcome: MatchOutcome.tbd),
        ]),
      ],
      preferences: {
        'my_clubs': ['FC東京'],
        'include_streaming': true,
      },
    );
    // ホームの今後の予定（次の試合のパネルには出さない）
    expect(find.byIcon(Icons.stadium), findsOneWidget);

    Future<void> expectBoth() async {
      expect(find.byIcon(Icons.stadium), findsNWidgets(3));
      expect(find.byIcon(Icons.tv), findsOneWidget);
    }

    await tapAndSettle(tester, bottomTab('検索'));
    await expectBoth();
    await tapAndSettle(tester, bottomTab('シーズン'));
    await tapAndSettle(tester, find.text(j1));
    await expectBoth();
    await tapAndSettle(tester, bottomTab('チーム'));
    await tapAndSettle(tester, find.text('FC東京').first);
    await expectBoth();
  });

  testWidgets('どの画面もスマホ幅・デスクトップ幅ではみ出さない', (tester) async {
    for (final size in const [Size(320, 640), Size(1280, 800)]) {
      await pumpApp(tester, size: size);
      final wide = size.width > 600;
      Future<void> tab(String label) => tapAndSettle(
            tester,
            wide ? find.widgetWithText(TextButton, label) : bottomTab(label),
          );
      expect(tester.takeException(), isNull, reason: 'home $size');
      await tapAndSettle(tester, find.text('＋ 試合を登録する'));
      expect(tester.takeException(), isNull, reason: 'form $size');
      await tapAndSettle(tester, find.byTooltip('戻る'));
      await tab('シーズン');
      await tapAndSettle(tester, find.text(j1));
      expect(tester.takeException(), isNull, reason: 'season $size');
      await tapAndSettle(tester, find.byType(MatchCard).first);
      expect(tester.takeException(), isNull, reason: 'detail $size');
      await tab('チーム');
      await tapAndSettle(tester, find.text('鹿島アントラーズ').first);
      expect(tester.takeException(), isNull, reason: 'team $size');
      await tab('検索');
      // 広い画面の設定は上部ナビから開く
      await tapAndSettle(
        tester,
        wide
            ? find.widgetWithText(TextButton, '設定')
            : find.byTooltip('設定'),
      );
      expect(tester.takeException(), isNull, reason: 'settings $size');
      await tapAndSettle(tester, find.text('チームの所属リーグ'));
      expect(tester.takeException(), isNull, reason: 'divisions $size');
      await tester.pumpWidget(const SizedBox());
      await Hive.close();
    }
  });
}
