# Flutter App Template - 開発ガイドライン

## プロジェクト概要

個人開発者向けのBattery-includedなFlutterテンプレートプロジェクトです。

## アーキテクチャパターン

- **Clean Architecture + MVVM**: ドメイン、データ、プレゼンテーション層の分離
- **Feature-based構造**: `lib/features/`配下に機能別モジュール配置
- **Riverpod状態管理**: riverpod_generatorによる型安全な状態管理

## コーディング規約

- **Lint**: very_good_analysis準拠の厳格なコード品質基準
- **Code Generation**: build_runnerによる自動コード生成を積極活用
- **Immutable Data**: freezedを使用したイミュータブルデータクラス
- **型安全性**: Dartの型システムを最大限活用

## 命名規則

- **ファイル名**: snake_case (例: `user_profile_card.dart`)
- **クラス名**: PascalCase (例: `UserProfileCard`)
- **変数・関数名**: camelCase (例: `getUserData`)
- **定数**: SCREAMING_SNAKE_CASE (例: `API_BASE_URL`)
- **プライベート**: アンダースコア接頭辞 (例: `_privateMethod`)

## よく使うコマンド

### 基本開発フロー
- `mise run dev`: 開発サーバー起動
- `mise run gen`: コード生成実行
- `mise run test`: テスト実行（カバレッジ付き）
- `mise run fix`: コード解析・フォーマット実行
- `mise run clean`: プロジェクトクリーンアップ

### ビルド・デプロイ
- `mise run build-android`: Android APK/AABビルド
- `mise run build-ios`: iOS IPAビルド
- `mise run build-web`: Web版ビルド

### メンテナンス
- `mise run upgrade`: 依存関係更新
- `mise run firebase`: Firebase設定

## 開発ワークフロー

1. **機能開発**: Domain → Data → Presentation の順で実装
2. **テスト**: 各層でのテストを必ず作成
3. **コード生成**: 変更後は`mise run gen`でコード生成実行
4. **品質チェック**: コミット前に`mise run fix`で品質確認

## ディレクトリ構造

```
lib/
├── core/           # 共通機能（DI、エラー、ネットワーク等）
├── features/       # 機能別モジュール
│   ├── auth/       # 認証機能
│   ├── user/       # ユーザー管理
│   └── settings/   # 設定機能
├── shared/         # 共有コンポーネント
│   ├── widgets/    # 共通Widget
│   ├── themes/     # テーマ定義
│   └── extensions/ # 拡張機能
└── app.dart        # アプリケーションエントリーポイント
```

## 技術スタック

- **State Management**: Riverpod (riverpod_generator)
- **Routing**: go_router
- **API Client**: Dio + Retrofit
- **Local DB**: Hive + Drift
- **Code Generation**: freezed, json_serializable, build_runner
- **Testing**: mockito, flutter_test

## 設計原則

- **個人開発者向け**: 小規模から始めて段階的にスケール可能
- **AI-first開発**: Claude Code等のAIツールが理解しやすい構造
- **Battery-included**: 認証・課金・分析等の必要機能を最初から統合
- **型安全性**: コンパイル時エラーを最大化してランタイムエラーを最小化

## テスト実行

```bash
# 全テスト実行
mise run test

# 特定のテスト
flutter test test/unit/user_service_test.dart

# カバレッジレポート生成
mise run coverage
```

## プロジェクト固有の特徴

- **MCP統合**: dart、git、gemini-cli、sqlite、openapi サーバー設定済み
- **mise管理**: 開発環境・ツール・コマンドをmise.tomlで一元管理
- **AI最適化**: Claude Code等のAIが効率的に開発支援できる構造

## 推奨開発アプローチ

1. **探索**: 既存コードベースとアーキテクチャを理解
2. **計画**: 機能要件を明確化し、実装方針を決定
3. **実装**: Domain → Data → Presentation の順で段階的に開発
4. **テスト**: 各層でのテスト作成とカバレッジ確認
5. **コミット**: 品質チェック後に意味のある単位でコミット

## 活用するべきツール

- dart
- sequentialthinking
- gemini-cli