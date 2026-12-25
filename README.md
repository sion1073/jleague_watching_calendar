# J.LEAGUE観戦カレンダー

J.LEAGUEの試合スケジュールと個人的なメモを管理するPWA（Progressive Web App）です。

## 特徴

- **PWA対応**: ブラウザから直接アクセス可能、ホーム画面に追加してアプリのように使用可能
- **オフライン動作**: Service Workerによりオフラインでも動作
- **ローカルストレージ**: データはブラウザ内（IndexedDB）に安全に保存
- **ログイン不要**: データは端末のブラウザ内にのみ保存され、サーバーには送信されません
- **データバックアップ**: JSONエクスポート/インポート機能

## 技術スタック

- **フロントエンド**: Flutter Web
- **ホスティング**: GitHub Pages
- **ストレージ**: Hive (IndexedDB wrapper)
- **将来予定**: Firebase Auth + GitHub OAuth、GitHub Gist連携

## 開発フェーズ

### フェーズ1: プロトタイプ（完了）
- [x] プロジェクトセットアップ
- [x] PWA設定
- [x] 簡易パスワード認証実装（のちに撤廃。データは端末ローカルのみのためログイン不要に）
- [x] データモデル設計
- [x] 基本UI実装

### フェーズ2: コア機能開発（完了）
- [x] 予定の登録・編集・削除
- [x] メモ機能
- [x] 検索・フィルタリング機能
- [x] エクスポート/インポート機能
- [x] スライドメニュー（AppDrawer）
- [x] 設定画面（配信視聴フラグ、My Club選択）

### フェーズ3: 本番化
- [ ] GitHub OAuth実装
- [ ] GitHub Gist連携（自動バックアップ）
- [ ] UI/UX改善

### 改善フェーズ
- [ ] データインポート（追加モード）で同名シーズンが重複登録される問題の解消
- [x] 試合リストの昇順/降順切り替え機能（設定画面から変更可）
- [x] 設定画面での変更がシーズン詳細画面に即時反映されない問題の解消
- [x] 画面デザインを「Matchday Navy」に刷新（4タブ構成・URL対応。仕様は `docs/v2/`）

## セットアップ

### 必要な環境
- Flutter SDK 3.38.9以上
- Dart 3.10.8以上

### インストール

```bash
# リポジトリをクローン
git clone https://github.com/yourusername/jleague_watching_calendar.git
cd jleague_watching_calendar

# 依存関係をインストール
flutter pub get

# Web向けにビルド
flutter build web --release

# 開発サーバーで実行
flutter run -d chrome
```

### 認証について

ログイン（パスワード認証）はありません。データはアクセスした端末のブラウザ内（IndexedDB）にのみ保存されるため、
別の端末やブラウザからアクセスしても空の状態から始まります。
端末間でデータを移す場合や、バックアップを取る場合は、設定画面の「データ管理」からエクスポート / インポートしてください。

## デプロイ

GitHub Pagesへのデプロイは自動化されています。

1. GitHubリポジトリの Settings > Pages に移動
2. Source を "GitHub Actions" に設定
3. `main` ブランチにプッシュすると自動デプロイ

デプロイ後、以下のURLでアクセス可能:
```
https://yourusername.github.io/jleague_watching_calendar/
```

## プロジェクト構造

```
jleague_watching_calendar/
├── lib/
│   ├── main.dart           # アプリのエントリーポイント
│   ├── app.dart / router.dart  # アプリ本体と画面遷移
│   ├── models/             # データモデル
│   ├── domain/             # 集計・並び順・検索
│   ├── platform/           # ブラウザ固有の処理
│   ├── theme/              # 配色などのデザイントークン
│   ├── services/           # ビジネスロジック（ストレージ、設定等）
│   ├── screens/            # 画面
│   ├── widgets/            # 再利用可能なウィジェット
│   └── utils/              # ユーティリティ関数
├── docs/
│   ├── common/             # 今も有効な仕様（データモデル、エンブレム管理）
│   ├── v1/                 # 刷新前の画面設計（過去の記録）
│   └── v2/                 # 現行の画面仕様（画面設計・画面遷移・ワイヤーフレーム）
├── web/
│   ├── index.html          # HTMLエントリーポイント
│   ├── manifest.json       # PWA設定
│   └── icons/              # アプリアイコン
├── .github/
│   └── workflows/
│       └── deploy.yml      # GitHub Actions設定
└── pubspec.yaml            # 依存関係設定
```

## ライセンス

Private - 個人利用のみ

## 開発記録

詳細な開発経緯と技術的な決定事項については、`ai_chat_log/` ディレクトリの議事録を参照してください。
