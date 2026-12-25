# データモデル使用ガイド

データの読み書きの実践的な方法です。項目の定義は [DATA_MODEL_OVERVIEW.md](DATA_MODEL_OVERVIEW.md) を参照してください。

## 目次

1. [初期設定](#初期設定)
2. [登録・更新・削除](#登録更新削除)
3. [読み取りと集計](#読み取りと集計)
4. [画面への反映](#画面への反映)
5. [エクスポート / インポート](#エクスポート--インポート)
6. [テスト](#テスト)
7. [トラブルシューティング](#トラブルシューティング)

## 初期設定

`lib/main.dart` で、画面を出す前に Hive を開きます（どの URL で開いても表示できるようにするため）。

```dart
await Hive.initFlutter();
registerHiveAdapters(); // Season / MatchResult / GoalScorer / MatchHighlight

final service = SeasonService();
await service.initialize();
await initializeDateFormatting('ja_JP', null);

final settings = AppSettings();
await settings.load();

runApp(MatchdayApp(settings: settings, store: SeasonStore(service)));
```

## 登録・更新・削除

### シーズンと試合の登録

```dart
final season = Season(name: '明治安田J1リーグ 2026/27', year: 2027);
await SeasonService().addSeason(season); // 先に Box へ入れてから保存できる

season.matches.add(
  MatchResult(
    matchDate: DateTime(2026, 12, 19),
    myClub: 'FC東京',
    opponent: '水戸ホーリーホック',
    score: '2-1',
    outcomeIndex: MatchOutcome.win.index,
    viewingTypeIndex: ViewingType.streaming.index,
    kickoffTime: '14:00',
    homeAwayIndex: HomeAway.home.index,
    goalScorers: [
      GoalScorer(name: '選手名', team: 'FC東京', minuteScored: 23),
    ],
  ),
);
await season.save();
```

### 更新

表示中の試合詳細が同じ試合を追えるように、**新しいオブジェクトへ置き換えず、本体を書き換えて**保存します。

```dart
match
  ..score = '3-1'
  ..outcome = MatchOutcome.win;
await season.save();
```

### 削除

```dart
season.matches.remove(match);
await season.save();

await season.delete(); // シーズンごと削除
```

別の画面で削除された可能性がある場合は、保存前に `season.isInBox` と `season.matches.contains(match)` を確認します。
確認せずに保存すると、削除したデータが復活することがあります。

## 読み取りと集計

集計と絞り込みは `lib/domain/match_queries.dart` にまとめています。

```dart
// 全試合（シーズンと組にして扱う）
final entries = allEntries(SeasonService().getAllSeasons());

// 「配信観戦を表示」の設定を適用
final visible = visibleEntries(entries, includeStreaming: false);

// 今後の予定（近い順）
final upcoming = upcomingEntries(visible, today: DateTime.now());

// 観戦統計
final stats = MatchStats.of(visible.map((e) => e.match));
print('総観戦数: ${stats.total} 勝率: ${formatWinRate(stats.winRate)}');

// 直近5試合の勝敗（古い → 新しい）
final form = recentForm(visible);

// 検索（空白区切りは AND）
final criteria = SearchCriteria()
  ..keyword = '鹿島 国立'
  ..outcome = MatchOutcome.win;
final results = searchMatches(entries, criteria);

// シーズン一覧（日本代表を除き、新しい順）
final seasons = listedSeasons(SeasonService().getAllSeasons());
```

## 画面への反映

`SeasonStore` が Box の変更通知を受け取るので、保存・削除の後に読み直しを呼ぶ必要はありません。

```dart
@override
Widget build(BuildContext context) {
  final seasons = SeasonStore.of(context).seasons; // 変更のたびに再構築される
  final settings = AppSettings.of(context);        // 設定の変更も同じ
  return Text('${seasons.length}シーズン / ${settings.myClubs.length}クラブ');
}
```

## エクスポート / インポート

`lib/services/data_transfer.dart` を使います。ファイルの選択とダウンロードは `lib/platform/browser.dart` です。

```dart
final service = SeasonService();

// エクスポート
downloadTextFile(exportFileName(DateTime.now()), buildExportJson(service));

// インポート
final data = ImportData.parse(text); // 読めないファイルは FormatException
await applyImport(service, data, ImportMode.replace);
```

`ImportData.parse` で全件を読み取れた場合だけ書き込みます。置き換えでは、新しいデータを書いた後で古いデータを消します。

## テスト

`bytes` を渡すと、ファイルを使わないメモリ上の Box になります。

```dart
await SeasonService().initialize(bytes: Uint8List(0));
```

画面全体を操作するテストは `test/helpers/test_app.dart` の `pumpApp` を使います。
「今日」は `appClock` を差し替えて固定します。

## トラブルシューティング

### `SeasonService is not initialized`

`initialize()` の前に使っています。`main()` で呼んでいるか確認してください。

### `Cannot write, unknown type`

アダプターが未登録です。`registerHiveAdapters()` を呼び、モデルを変えた場合は
`dart run build_runner build --delete-conflicting-outputs` を実行してください。

### `This object is currently not in a box`

`save()` するシーズンが Box にありません。新規なら `addSeason` を先に呼びます。削除済みの場合は保存しないでください。

### データが保存されない

試合や得点者を書き換えただけでは保存されません。親の `season.save()` を呼んでください。
