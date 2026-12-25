# チームエンブレム管理仕様

## 概要

チームエンブレムの画像をアセットとして同梱し、ホーム・チーム一覧・チーム詳細・設定・所属リーグの画面で表示します。
J1〜J3 の全60クラブと日本代表の画像を登録済みです。

自由入力のチーム（海外クラブや各国代表など）には画像がないため、短いチーム名を入れた円を表示します。

---

## ファイル構成

```
assets/emblems/
├── jleague/    ← Jリーグ全クラブ（60件）
└── national/   ← 日本代表（japan.png）
```

ディビジョン（J1/J2/J3）ではなく `jleague/` にまとめて置くため、昇降格があってもパスは変わりません。
2つのディレクトリは `pubspec.yaml` の `assets` に登録しています。

---

## 画像の仕様

| 項目 | 内容 |
|------|------|
| 形状 | **正方形**（正方形でないと上下か左右が切れます） |
| サイズ | 800×800px 前後。表示する大きさに縮めて読み込むので、大きくてもメモリは増えません |
| 形式 | PNG（背景は透過か白） |
| 余白 | 実体が画像の中央にまとまっていれば可。円の内側の正方形に表示します |

### ファイル名

半角英小文字の地名を基本にします。同じ地名のクラブは次のように区別しています。

| クラブ | ファイル名 |
|--------|-----------|
| FC東京 / 東京ヴェルディ | `ftokyo.png` / `tokyov.png` |
| ガンバ大阪 / セレッソ大阪 / FC大阪 | `gosaka.png` / `cosaka.png` / `fosaka.png` |
| 川崎フロンターレ | `kawasakif.png` |
| 横浜F・マリノス / 横浜FC | `yokohamafm.png` / `yokohamafc.png` |
| 栃木SC / 栃木シティ | `tochigi.png` / `tochigic.png` |
| ヴィッセル神戸 | `kobe.png` |
| カマタマーレ讃岐 | `sanuki.png` |

---

## チームとエンブレムの紐づけ

`lib/constants/team_constants.dart` の `allTeamInfoList` が唯一の定義元です。

```dart
TeamInfo(
  name: '浦和レッズ',
  division: 'J1',
  emblemAssetPath: 'assets/emblems/jleague/urawa.png',
),
```

| フィールド | 型 | 説明 |
|-----------|-----|------|
| `name` | `String` | チーム名（試合データの文字列と一致させる） |
| `division` | `String` | アプリ標準の所属（`'J1'` / `'J2'` / `'J3'` / `'national'`） |
| `emblemAssetPath` | `String?` | アセットのパス。`null` なら短いチーム名の円を表示 |

同じファイルに、次の定義もあります。

| 定義 | 内容 |
|------|------|
| `teamShortName(name)` | 画像がない時に円へ入れる短い名前（定義にないチームは先頭2文字） |
| `compareNorthToSouth` | 本拠地の北から南の順（所属リーグ画面や設定の並びに使用） |

---

## 追加・差し替えの手順

1. 正方形の画像を `assets/emblems/jleague/` に置く
2. `team_constants.dart` の `emblemAssetPath` を合わせる
3. `flutter test` を実行する（`test/constants/team_constants_test.dart` が、パスの打ち間違い・ファイル不足・使い回しを検出します）
4. アプリを起動し直す

新しいクラブを追加する場合は、`teamShortName` の一覧と北から南の順にも追加します。

---

## 昇降格の対応

アプリの「設定 → チームの所属リーグ」で変更できます（ブラウザに保存され、コードの修正は不要）。
アプリ標準の所属そのものを変える場合は `division` を書き換えます。どちらの場合も画像のパスは変わりません。

---

## 表示 Widget

`lib/widgets/team_emblem_widget.dart` の `TeamEmblemWidget` を使います。

```dart
TeamEmblemWidget(teamName: '浦和レッズ', size: 60); // size は省略可（52）
```

| パラメータ | 型 | デフォルト | 説明 |
|-----------|-----|-----------|------|
| `teamName` | `String` | 必須 | チーム名 |
| `size` | `double` | `52` | 円の直径 |

### 表示ロジック

- 白い円に薄水色の枠（直径の6%）を描き、直径の72%の正方形に画像を表示します（`BoxFit.cover`）
- 読み込み中・読み込み失敗・画像未登録の場合は、短いチーム名の円を表示します

---

## 利用条件について

エンブレムは各クラブ・団体の商標です。このアプリは GitHub Pages で公開されるため、画像を追加・差し替える時は利用条件を確認してください。
