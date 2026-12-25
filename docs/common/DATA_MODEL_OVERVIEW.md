# データモデル設計概要

## 概要

観戦記録はブラウザの IndexedDB（Hive）に保存します。サーバーはありません。
表示設定などはブラウザの localStorage（SharedPreferences）に保存します。

使い方のコード例は [DATA_MODEL_USAGE.md](DATA_MODEL_USAGE.md) を参照してください。

## データ構造

```
Season (シーズン) - typeId: 0
├── name: String                          # シーズン名（例: "明治安田J1リーグ 2026/27"）
├── year: int                             # 年度（試合がない間の並び順に使用）
└── matches: List<MatchResult>
    └── MatchResult (試合) - typeId: 1
        ├── matchDate: DateTime           # 試合日
        ├── myClub: String                # My Club 名
        ├── opponent: String              # 対戦相手名
        ├── score: String                 # "3-2"（My Club が先）。未入力は空文字
        ├── outcomeIndex: int             # MatchOutcome
        ├── goalScorers: List<GoalScorer>
        │   └── GoalScorer (得点者) - typeId: 2
        │       ├── name: String          # 得点者名
        │       ├── team: String          # 所属チーム名
        │       └── minuteScored: int?    # 得点時間（分）
        ├── memo: String                  # メモ
        ├── viewingTypeIndex: int         # ViewingType
        ├── highlight: MatchHighlight?
        │   └── MatchHighlight - typeId: 3
        │       ├── url: String           # YouTube の URL
        │       └── title: String         # 既定は「ハイライト」
        ├── kickoffTime: String?          # "HH:mm"
        ├── homeAwayIndex: int?           # HomeAway
        └── stadium: String?              # スタジアム名
```

### 列挙型

| 型 | 値（保存する番号順） | 画面の表示 |
|----|----------------------|-----------|
| `MatchOutcome` | `win`, `lose`, `draw`, `tbd`, `watch` | WIN / LOSE / DRAW / 予定 / 観戦 |
| `ViewingType` | `stadium`, `streaming` | スタジアム / 配信 |
| `HomeAway` | `home`, `away` | HOME / AWAY |

- `watch`（観戦）は、勝敗を付けない中立の観戦です。終了した試合として総観戦数に含め、勝率の分母には含めません。
- `tbd` は結果が未入力の予定です。
- 端末内（Hive）には番号で保存するため、**列挙型の値の順番と `HiveField` の番号は変えないでください**。追加は末尾に行います。

### 特別なシーズン

シーズン名が `日本代表` のシーズンは、シーズン一覧に表示しません。試合は「チーム → 日本」から追加します。

## 集計の定義

画面の集計は `lib/domain/match_queries.dart` の `MatchStats` が行います。

| 項目 | 定義 |
|------|------|
| 総観戦数 | 勝ち＋引き分け＋負け＋観戦 |
| 勝率 | 勝ち ÷（勝ち＋引き分け＋負け）。対象がなければ表示しない |
| 今後の予定 | `tbd` で、試合日が今日以降のもの |

「配信観戦を表示」が OFF の時は、配信の試合を集計と一覧から除きます（検索と試合詳細は除きません）。

## エクスポートの JSON 形式

```json
{
  "version": "1.0.0",
  "exportDate": "2026-12-25T17:10:46.000",
  "seasons": [
    {
      "name": "明治安田J1リーグ 2026/27",
      "year": 2027,
      "matches": [
        {
          "matchDate": "2026-12-19T00:00:00.000",
          "myClub": "FC東京",
          "opponent": "水戸ホーリーホック",
          "score": "0-0",
          "outcome": "draw",
          "viewingType": "streaming",
          "goalScorers": [{ "name": "選手名", "team": "FC東京", "minuteScored": 23 }],
          "memo": "",
          "highlight": { "url": "https://youtu.be/xxxxxxxxxxx", "title": "ハイライト" },
          "kickoffTime": "14:00",
          "homeAway": "away",
          "stadium": null
        }
      ]
    }
  ]
}
```

含まれるのはシーズンと試合だけです。表示設定・My Club・所属リーグの変更は含まれません。
試合には ID がありません。画面の URL は「シーズンのキー＋シーズン内の位置」で指定します。

## 設定の保存（localStorage）

| キー | 内容 | 既定値 |
|------|------|--------|
| `include_streaming` | 配信観戦を表示 | `false` |
| `match_sort_ascending` | 観戦履歴を昇順で表示 | `false` |
| `my_clubs` | My Club（並び順がチーム一覧の順） | `["日本"]` |
| `selected_leagues` | 対戦相手の候補に出すリーグ | `["j1","j2","j3"]` |
| `team_division_overrides` | 所属リーグの変更分 | なし |
| `started_empty` | 歓迎画面で「空の状態で始める」を選んだ | `false` |

## 実装ファイル

| ファイル | 説明 |
|---------|------|
| [lib/models/season.dart](../../lib/models/season.dart) | シーズン |
| [lib/models/match_result.dart](../../lib/models/match_result.dart) | 試合と列挙型 |
| [lib/models/goal_scorer.dart](../../lib/models/goal_scorer.dart) | 得点者 |
| [lib/models/match_highlight.dart](../../lib/models/match_highlight.dart) | ハイライト |
| [lib/services/season_service.dart](../../lib/services/season_service.dart) | Hive の読み書き |
| [lib/services/season_store.dart](../../lib/services/season_store.dart) | データの変更を画面へ通知 |
| [lib/services/data_transfer.dart](../../lib/services/data_transfer.dart) | エクスポート / インポート |
| [lib/services/app_settings.dart](../../lib/services/app_settings.dart) | 設定 |
| [lib/domain/match_queries.dart](../../lib/domain/match_queries.dart) | 集計・並び順・予定・検索 |
| [lib/utils/sample_data.dart](../../lib/utils/sample_data.dart) | サンプルデータ |

## モデルを変更する時の手順

1. モデルクラスを編集する（`HiveField` は新しい番号を末尾に追加し、任意項目にする）
2. `dart run build_runner build --delete-conflicting-outputs`
3. `toJson` / `fromJson` を合わせる（古い JSON を読めるように、欠けた項目には既定値を入れる）
4. `flutter test`

## 変更履歴

| 日付 | 内容 |
|------|------|
| 2026-02-05 | 初版 |
| 2026-12-23 | `homeTeam`→`myClub`、`awayTeam`→`opponent`、`dazn`→`streaming` に改名（以前の JSON は変換が必要） |
| 2026-12-25 | 画面刷新に合わせて記述を更新（保存形式の変更はなし） |
