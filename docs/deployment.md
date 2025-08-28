# アプリ公開ガイド

## 1. ビルド設定

### 本番ビルドコマンド
```bash
# Android
flutter build appbundle --release

# iOS  
flutter build ipa --release
```

### 環境別設定
```dart
enum Environment { development, production }

class EnvironmentConfig {
  static String get apiBaseUrl {
    switch (Environment.fromEnvironment('ENV')) {
      case Environment.development:
        return 'https://api-dev.example.com';
      case Environment.production:
        return 'https://api.example.com';
    }
  }
}
```

## 2. ストア公開

### Google Play Console
1. App Bundle（`.aab`）をアップロード
2. ストア情報を入力
3. 審査後に公開

### App Store Connect  
1. IPA（`.ipa`）をアップロード
2. App情報を入力
3. 審査後に公開

## 3. CI/CD（Codemagic）

個人開発に最適化されたCI/CDパイプライン：

```yaml
# codemagic.yaml
workflows:
  flutter-workflow:
    name: Flutter Workflow
    max_build_duration: 60
    environment:
      flutter: stable
    scripts:
      - name: Get Flutter packages
        script: flutter packages pub get
      - name: Generate code
        script: dart pub run build_runner build --delete-conflicting-outputs
      - name: Flutter analyze
        script: flutter analyze
      - name: Flutter test
        script: flutter test
      - name: Build APK
        script: flutter build apk --release
    artifacts:
      - build/**/outputs/**/*.apk
    publishing:
      google_play:
        credentials: $GCLOUD_SERVICE_ACCOUNT_CREDENTIALS
        track: internal
```

### 設定手順
1. [Codemagic](https://codemagic.io)でアカウント作成
2. GitHubリポジトリを連携
3. 上記YAMLファイルをプロジェクトルートに配置

## 4. 関連ドキュメント

- **環境構築**: [quick-start.md](quick-start.md)
- **開発ガイド**: [development-guide.md](development-guide.md)
- **テスト**: [testing.md](testing.md)