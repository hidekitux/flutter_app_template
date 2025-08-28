# Flutter App Template

個人開発者向けBattery-included Flutterテンプレート

![Flutter](https://img.shields.io/badge/Flutter-3.24.0-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.5.0-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![CI](https://github.com/com.example/flutter_app_template/workflows/Flutter%20Test/badge.svg)
![Coverage](https://img.shields.io/codecov/c/github/com.example/flutter_app_template.svg)

## 🚀 概要

個人開発者向けのBattery-includedなFlutterテンプレートです。
Clean Architecture + MVVM + Feature-based構造を採用し、AI開発支援対応（Claude Code等）も含んでいます。

## 🏗️ アーキテクチャ

- **Clean Architecture + MVVM**: ドメイン、データ、プレゼンテーション層の分離
- **Feature-based構造**: `lib/features/`配下に機能別モジュール配置  
- **Riverpod状態管理**: riverpod_generatorによる型安全な状態管理

## 🛠️ 技術スタック

- **State Management**: Riverpod (riverpod_generator)
- **Routing**: go_router
- **API Client**: Dio + Retrofit
- **Local Storage**: SharedPreferences, SecureStorage, Hive
- **Code Generation**: freezed, json_serializable, build_runner
- **Testing**: mockito, mocktail, flutter_test
- **Linting**: very_good_analysis

## 📁 ディレクトリ構造

```
lib/
├── core/           # 共通機能（DI、エラー、ネットワーク等）
├── features/       # 機能別モジュール
│   ├── auth/       # 認証機能
│   ├── profile/    # プロフィール管理  
│   └── settings/   # 設定機能
├── shared/         # 共有コンポーネント
│   ├── widgets/    # 共通Widget
│   ├── themes/     # テーマ定義
│   └── extensions/ # 拡張機能
└── app.dart        # アプリケーションエントリーポイント
```

## 🚀 開発開始

### 1. 依存関係取得
```bash
flutter pub get
```

### 2. コード生成
```bash
dart run build_runner build
```

### 3. アプリ起動
```bash
# 開発環境で起動（Flavorを使用）
flutter run --flavor development

# または mise コマンドを使用
mise run dev
```

## 🏗️ ビルド

### Android
```bash
# 開発環境用APK
flutter build apk --debug --flavor development

# 本番環境用APK  
flutter build apk --release --flavor production
```

### iOS
```bash
# 開発環境用（コード署名なし）
flutter build ios --debug --no-codesign

# 本番環境用
flutter build ios --release
```

## 🧪 テスト

```bash
# 全テスト実行
flutter test

# テストカバレッジ
flutter test --coverage
```

## 🔍 解析

```bash
# 静的解析
flutter analyze

# コードフォーマット  
dart format .
```

## 📝 生成コマンド

このテンプレートから新しいプロジェクトを生成：

```bash
# Mason CLIをインストール
dart pub global activate mason_cli

# ローカルbrickを追加  
mason add flutter_app_template --path bricks/flutter_app_template

# 新プロジェクト生成
mason make flutter_app_template
```

## 🎯 特徴

- ✅ **Battery-included**: 認証・設定・テーマ切り替え機能標準搭載
- ✅ **AI-first開発**: Claude Code等AIツール対応
- ✅ **型安全性**: riverpod_generator + freezed による堅牢な型システム
- ✅ **テスト環境**: Unit/Widget/Integrationテスト基盤
- ✅ **コード品質**: very_good_analysis準拠の厳格なLint
- ✅ **スケーラブル**: 個人開発からチーム開発まで対応
- ✅ **CI/CD**: GitHub Actions完備（テスト・ビルド・リリース自動化）
- ✅ **Todoアプリサンプル**: Clean Architecture実装例

## 🚢 CI/CD

このプロジェクトはGitHub Actionsを使用した完全なCI/CDパイプラインを備えています：

### ワークフロー

- **Flutter Test**: プッシュ/PR時の自動テスト実行
- **Flutter Build**: マルチプラットフォームビルド検証
- **PR Check**: コード品質・フォーマット・サイズチェック
- **Release**: タグプッシュ時の自動リリース作成
- **Maintenance**: 依存関係の定期更新・セキュリティスキャン

### セキュリティ

セキュリティ脆弱性の報告は[SECURITY.md](.github/SECURITY.md)をご覧ください。

## 🤝 コントリビューション

プルリクエストは歓迎です！詳細は[CONTRIBUTING.md](.github/CONTRIBUTING.md)をご覧ください。

## 📄 ライセンス

MIT License