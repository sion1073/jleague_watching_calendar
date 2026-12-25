# データモデル

このディレクトリには、Hive に保存するモデルがあります。

| ファイル | クラス | typeId |
|---------|--------|--------|
| `season.dart` | `Season` | 0 |
| `match_result.dart` | `MatchResult`（`MatchOutcome` / `ViewingType` / `HomeAway`） | 1 |
| `goal_scorer.dart` | `GoalScorer` | 2 |
| `match_highlight.dart` | `MatchHighlight` | 3 |

`*.g.dart` は自動生成です。モデルを変えたら作り直してください。

```bash
dart run build_runner build --delete-conflicting-outputs
```

項目の定義、集計の定義、JSON 形式、使い方は次を参照してください。

- [データモデル設計概要](../../docs/common/DATA_MODEL_OVERVIEW.md)
- [データモデル使用ガイド](../../docs/common/DATA_MODEL_USAGE.md)
