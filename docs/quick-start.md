# 🚀 セットアップ & 環境構築ガイド

## 1. クイックスタート（5分）

### 前提条件
- [mise](https://mise.jdx.dev/) がインストール済み
- Git がインストール済み

### 手順
```bash
# 1. リポジトリ取得
git clone https://github.com/hidekitux/flutter_app_template.git my_app
cd my_app

# 2. 環境セットアップ（自動）
mise install && mise run setup

# 3. アプリ起動
mise run dev
```

✅ アプリが起動すれば完了！

## 2. mise環境管理詳細

### miseインストール
```bash
# macOS / Linux
curl https://mise.jdx.dev/install.sh | sh

# Homebrew
brew install mise

# シェル設定
echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
```

### 自動セットアップ内容
`mise install && mise run setup` で以下が実行されます：
- ✅ Flutter SDK インストール
- ✅ Dart SDK インストール  
- ✅ Bun（JavaScript runtime）インストール
- ✅ プロジェクト依存関係取得
- ✅ コード生成実行
- ✅ Firebase CLI インストール

### よく使うコマンド
| コマンド | 用途 |
|----------|------|
| `mise run dev` | 開発サーバー起動 |
| `mise run test` | テスト実行 |
| `mise run analyze` | コード解析 |
| `mise run generate` | コード生成 |
| `mise run clean` | プロジェクトリセット |

## 3. IDE設定

### VS Code（推奨）
必須拡張機能：
- Flutter
- Dart

## 4. 簡単セットアップ機能（オプション）

### 🔐 Firebase Auth 設定
```bash
# Firebaseプロジェクト作成と設定
mise run firebase-setup

# 設定ファイル配置
# - ios/Runner/GoogleService-Info.plist
# - android/app/google-services.json

# Authentication有効化
firebase auth:import --provider google
firebase auth:import --provider email
```

### 💰 RevenueCat 課金設定
```bash
# 1. RevenueCatアカウント作成
# 2. API Keyを.envファイルに設定
echo "REVENUECAT_API_KEY=your_api_key" >> .env

# 3. ストア設定
# App Store Connect / Google Play Consoleで商品登録
```

### 📺 AdMob 広告設定
```bash
# 1. AdMobアカウント作成
# 2. アプリ登録と広告ユニット作成
# 3. App IDを.envファイルに設定
echo "ADMOB_APP_ID_ANDROID=ca-app-pub-your-id" >> .env
echo "ADMOB_APP_ID_IOS=ca-app-pub-your-id" >> .env
```

### 📈 Firebase Analytics 設定
```bash
# Firebase ConsoleでAnalytics有効化
# 自動で基本イベント収集開始
# カスタムイベントはコードで定義
```

### 環境別設定
```bash
# 環境別Firebaseプロジェクト
firebase use myapp-dev-12345 --alias dev
firebase use myapp-prod-12345 --alias production

# 環境変数ファイル
# .env.dev、.env.prod で環境別設定管理
```

## 5. トラブルシューティング

### よくある問題

#### `mise: command not found`
```bash
curl https://mise.jdx.dev/install.sh | sh
# シェル再起動が必要
```

#### Flutter エラー
```bash
mise run clean
flutter doctor -v
```

#### コード生成エラー
```bash
dart pub run build_runner clean
dart pub run build_runner build --delete-conflicting-outputs
```

#### Hot Reload が効かない
1. ファイル保存確認
2. エラー確認
3. `R` キーでホットリスタート

### デバッグツール
- **Flutter Inspector**: Widget Tree可視化
- **DevTools**: パフォーマンス分析
- **Chrome DevTools**: Web開発時

## 6. 次のステップ

- **日常開発**: [development-guide.md](development-guide.md)
- **アーキテクチャ**: [architecture.md](architecture.md)
- **テスト**: [testing.md](testing.md)
- **デプロイメント**: [deployment.md](deployment.md)