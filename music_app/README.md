# Music Manager

ローカル音楽ファイル管理アプリ

## 概要

Music Managerは、Androidデバイスに保存されているローカル音楽ファイルを効率的に管理・再生するためのFlutterアプリケーションです。

## 主な機能

- ✅ **音楽ライブラリ管理**
  - 曲のリスト表示
  - アーティスト別表示
  - アルバム別表示
  - ソート機能

- ✅ **プレイリスト機能**
  - プレイリストの作成・編集・削除
  - 曲の追加・削除
  - 曲順の並び替え

- ✅ **お気に入り機能**
  - お気に入り曲の管理
  - ワンタップでの登録・解除

- 🚧 **音楽再生機能**（実装予定）
  - 基本的な再生コントロール
  - バックグラウンド再生
  - リピート・シャッフル再生

- 🚧 **歌詞表示機能**（実装予定）
  - LRC形式の歌詞対応
  - タイムスタンプ同期

- ✅ **設定機能**
  - ライブラリの再スキャン
  - テーマ切り替え（ライト/ダーク）

## 技術スタック

### フレームワーク
- **Flutter** 3.35.5
- **Dart** 3.9.2

### アーキテクチャ
- **クリーンアーキテクチャ**
  - Presentation Layer（UI）
  - Domain Layer（ビジネスロジック）
  - Data Layer（データアクセス）

### 主要パッケージ
- **状態管理**: flutter_riverpod
- **音楽関連**: 
  - on_audio_query（音楽ファイルスキャン）
  - just_audio（音楽再生）
  - audio_service（バックグラウンド再生）
- **データベース**: sqflite
- **UI**: cached_network_image, flutter_slidable
- **パーミッション**: permission_handler

## プロジェクト構造

```
lib/
├── core/                        # コア機能
│   ├── constants/              # 定数
│   ├── theme/                  # テーマ設定
│   ├── utils/                  # ユーティリティ
│   └── error/                  # エラー処理
├── data/                       # データ層
│   ├── models/                 # データモデル
│   ├── datasources/            # データソース
│   └── repositories/           # リポジトリ実装
├── domain/                     # ドメイン層
│   ├── entities/               # エンティティ
│   ├── repositories/           # リポジトリインターフェース
│   └── usecases/              # ユースケース
└── presentation/               # プレゼンテーション層
    ├── pages/                  # 画面
    ├── widgets/                # ウィジェット
    └── providers/              # Riverpod Provider
```

## セットアップ

### 前提条件
- Flutter SDK 3.35.5以上
- Android Studio または VS Code
- Android SDK（Android 5.0 / API level 21以上）

### インストール

1. リポジトリをクローン
```bash
git clone <repository-url>
cd music_app/music_app
```

2. 依存関係を取得
```bash
flutter pub get
```

3. アプリを実行
```bash
flutter run
```

## ビルド

### デバッグビルド
```bash
flutter build apk --debug
```

### リリースビルド
```bash
flutter build apk --release
```

### AABビルド（Google Play用）
```bash
flutter build appbundle --release
```

## パーミッション

アプリは以下の権限を要求します：

- **READ_EXTERNAL_STORAGE**（Android 12以下）
- **READ_MEDIA_AUDIO**（Android 13以上）
- **WAKE_LOCK**（バックグラウンド再生用）
- **FOREGROUND_SERVICE**（バックグラウンド再生用）

## 開発状況

### ✅ 完了
- [x] プロジェクト基盤の構築
- [x] データベース設計
- [x] 基本的なUI構築
- [x] 曲一覧表示
- [x] プレイリスト管理
- [x] 設定画面

### 🚧 進行中
- [ ] 音楽再生機能
- [ ] アーティスト・アルバム詳細画面
- [ ] 検索機能

### 📝 予定
- [ ] 歌詞表示機能
- [ ] アルバムアート表示改善
- [ ] プレイヤーUI
- [ ] ウィジェット対応

## ライセンス

このプロジェクトは開発中です。

## 作成日

2025年10月4日

## バージョン

1.0.0
