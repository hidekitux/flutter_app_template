# Flutter App Template - 技術スタック

## 1. フロントエンド

### コア技術
- **Flutter**: 最新安定版
  - クロスプラットフォーム開発フレームワーク
  - iOS/Android/Web対応
  
- **Dart**: 最新安定版
  - 型安全な言語
  - 優れたパフォーマンス

### 状態管理
- **Riverpod**
  - タイプセーフな状態管理
  - AIが理解しやすい明確な構造
  - 優れたテスタビリティ
  - コンパイル時の型チェック

### ルーティング
- **go_router**
  - 宣言的ルーティング
  - ディープリンク対応
  - Web URLサポート
  - ナビゲーションガード

### UIシステム
- **Material 3 Design System**
  - 最新のマテリアルデザイン
  - ダークモード対応
  - アダプティブデザイン
  - カスタマイズ可能なテーマ

## 2. バックエンド連携

### API通信
- **Dio**
  - 高機能HTTPクライアント
  - インターセプター対応
  - リトライ機能
  - タイムアウト管理

- **Retrofit**
  - タイプセーフなAPI定義
  - コード生成による自動化
  - RESTful API対応

### コード生成（build_runner）
- **freezed + freezed_annotation**
  - イミュータブルなデータクラス自動生成
  - パターンマッチング、ユニオン型
  - `copyWith`、`toString`、`==`メソッド自動生成

- **json_serializable + json_annotation**  
  - JSON変換コード自動生成
  - `fromJson`、`toJson`メソッド生成
  - カスタムコンバーター、ネストオブジェクト対応

- **riverpod_generator + riverpod_annotation**
  - プロバイダーコード自動生成
  - 型安全な依存注入
  - ボイラープレートコード削減

- **retrofit_generator + retrofit**
  - REST API クライアント自動生成  
  - Dio統合、型安全なAPI呼び出し
  - リクエスト/レスポンス型チェック

## 3. ローカルストレージ

### 軽量データストレージ
- **Hive**
  - NoSQLデータベース
  - 高速な読み書き
  - 暗号化対応
  - オフライン対応

### 構造化データストレージ
- **Drift + drift_dev**
  - リレーショナルデータベース
  - 型安全なクエリ自動生成
  - マイグレーション対応
  - DAOクラス自動生成

### 設定値ストレージ
- **SharedPreferences**
  - シンプルなキーバリューストア
  - プラットフォーム標準
  - 小規模データ向け

## 4. 収益化

### アプリ内課金
- **purchases_flutter (RevenueCat)**
  - クロスプラットフォーム課金
  - サブスクリプション管理
  - 収益分析
  - A/Bテスト対応

プラットフォーム別：
- **iOS**: StoreKit統合
- **Android**: Google Play Billing統合

### 広告
- **Google AdMob**
  - バナー広告
  - インタースティシャル広告
  - リワード広告
  - ネイティブ広告

## 5. アナリティクス・モニタリング

### 分析
- **Firebase Analytics**
  - イベントトラッキング
  - ユーザーセグメント
  - コンバージョン追跡
  - リアルタイムダッシュボード

### クラッシュレポート
- **Firebase Crashlytics**
  - 自動クラッシュレポート
  - エラーグルーピング
  - リアルタイムアラート
  - スタックトレース

## 6. 認証・セキュリティ

### 認証
- **Firebase Auth**
  - メール/パスワード認証
  - ソーシャルログイン
  - 電話番号認証
  - 匿名認証

### セキュリティ
- **暗号化**
  - flutter_secure_storage
  - データ暗号化
  - Certificate Pinning

- **認可**
  - JWT トークン
  - OAuth 2.0
  - Role-based access control

## 7. 開発ツール

### テスティング
- **mockito + build_runner**
  - モッククラス自動生成
  - @GenerateMocks アノテーション
  - タイプセーフなモック

- **Unit Tests**
  - ビジネスロジックのテスト
  - カバレッジ計測

- **Widget Tests**
  - UIコンポーネントのテスト
  - インタラクションテスト

- **Integration Tests**
  - E2Eテスト
  - 実機テスト

### CI/CD
- **Codemagic**
  - Flutter専用に最適化されたCI/CD
  - 月500ビルド分無料（個人開発に十分）
  - ワンクリックでApp Store/Google Playへデプロイ
  - コード署名の自動管理
  - YAMLベースの簡単な設定
  - Testflightへの自動配信
  - Slack/Discord通知統合

### コード品質
- **very_good_analysis**
  - Very Good Venturesが提供する厳格なリントルール
  - flutter_lintsより厳しい品質基準
  - 業界標準のベストプラクティス
  - 定期的な更新とメンテナンス

- **very_good_coverage**
  - CI/CDでのカバレッジ強制
  - 最小カバレッジ率の設定
  - GitHub Actions統合

- **custom_lint**
  - プロジェクト固有のルール
  - カスタム検証

### AI開発支援
- **Dart MCP Server**（実験的）
  - 最新のDart SDKで利用可能
  - AIがプロジェクトと直接対話可能
  - エラー解析・修正の自動化
  - パッケージ検索とdependency管理
  - テスト実行とコードフォーマット
  - Claude、Cursor、VS Code等のAIツールと連携

## 8. パッケージ管理

### 必須パッケージ
```yaml
dependencies:
  # 状態管理
  flutter_riverpod:
  riverpod_annotation:
  
  # ルーティング
  go_router:
  
  # API通信
  dio:
  retrofit:
  
  # データモデル
  freezed_annotation:
  json_annotation:
  
  # ローカルストレージ
  hive_flutter:
  drift:
  shared_preferences:
  
  # 収益化
  purchases_flutter:
  google_mobile_ads:
  
  # Firebase
  firebase_core:
  firebase_auth:
  firebase_analytics:
  firebase_crashlytics:

dev_dependencies:
  # コード生成エンジン
  build_runner:
  
  # コード生成パッケージ
  freezed:
  json_serializable:
  retrofit_generator:
  riverpod_generator:
  drift_dev:
  
  # テスト + モック生成
  flutter_test:
    sdk: flutter
  mockito:
  
  # リント
  very_good_analysis:
  custom_lint:
```

## 9. 選定基準

### パッケージ選定の原則
1. **メンテナンス状況**: 活発に更新されている
2. **コミュニティ**: 大規模なユーザーベース
3. **ドキュメント**: 充実したドキュメント
4. **互換性**: Flutter最新版対応
5. **ライセンス**: ビジネス利用可能

### 技術選定の理由
- **Riverpod**: Provider後継で型安全性が高い
- **go_router**: Flutter公式推奨のルーティング
- **Dio/Retrofit**: エンタープライズで実績
- **RevenueCat**: 課金実装を大幅に簡素化
- **Firebase**: Google製で統合が容易