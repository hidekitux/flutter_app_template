# Flutter App Template - 日常開発ガイド

> **前提**: [quick-start.md](quick-start.md) で環境構築が完了していること

## 1. 開発フロー

### 日常の開発サイクル
```bash
# 1. 開発開始
mise run dev

# 2. コード変更 → 自動ホットリロード

# 3. テスト実行
mise run test

# 4. コード解析
mise run analyze

# 5. コミット
git add . && git commit -m "feature: 新機能追加"
```

## 2. コード生成（build_runner）

### 自動生成対象
- **Freezedクラス**: `@freezed` アノテーション付きクラス
- **JSON変換**: `@JsonSerializable()` アノテーション付きクラス  
- **Riverpodプロバイダー**: `@riverpod` アノテーション付き関数/クラス
- **Retrofit APIクライアント**: `@RestApi()` アノテーション付きクラス
- **Driftデータベース**: `@DataClassName()` アノテーション付きテーブル
- **Mockitoモック**: `@GenerateMocks([])` アノテーション付きクラス

### 実行コマンド
```bash
# 一回だけ実行
mise run generate

# ファイル監視モード（開発時推奨）
dart pub run build_runner watch

# 強制的に再生成（競合ファイル削除）
dart pub run build_runner build --delete-conflicting-outputs

# 生成ファイルクリーンアップ
dart pub run build_runner clean
```

### 生成ファイル命名規則
- `user.dart` → `user.freezed.dart` + `user.g.dart`
- `api_client.dart` → `api_client.g.dart` 
- `database.dart` → `database.g.dart`
- `mock_repository.dart` → `mock_repository.mocks.dart`

## 3. 新機能開発フロー

### 1. 機能設計
1. 要件を明確化
2. ユーザーストーリーを作成
3. API設計（必要に応じて）
4. UI/UXワイヤーフレーム作成

### 2. 実装手順
1. **Domain Layer**から開始
   ```dart
   // Entity定義
   class UserEntity {
     final String id;
     final String name;
     // ...
   }
   
   // Repository Interface定義
   abstract class UserRepository {
     Future<UserEntity> getUser(String id);
   }
   
   // UseCase定義
   class GetUserUseCase {
     final UserRepository repository;
     // ...
   }
   ```

2. **Data Layer**を実装
   ```dart
   // Model定義（自動生成対応）
   @freezed
   class UserModel with _$UserModel {
     const factory UserModel({
       required String id,
       required String name,
     }) = _UserModel;
     
     factory UserModel.fromJson(Map<String, dynamic> json) =>
         _$UserModelFromJson(json);
   }
   
   // API定義（自動生成対応）
   @RestApi(baseUrl: 'https://api.example.com')
   abstract class UserApiClient {
     factory UserApiClient(Dio dio) = _UserApiClient;
     
     @GET('/users/{id}')
     Future<UserModel> getUser(@Path('id') String id);
   }
   ```

3. **Presentation Layer**を実装
   ```dart
   // Provider定義
   @riverpod
   class UserNotifier extends _$UserNotifier {
     @override
     AsyncValue<UserEntity?> build() {
       return const AsyncValue.data(null);
     }
     
     Future<void> loadUser(String id) async {
       // ...
     }
   }
   
   // Widget実装
   class UserScreen extends ConsumerWidget {
     // ...
   }
   ```

### 3. テスト作成
```bash
# 全テスト実行
mise run test

# Unit Tests
flutter test test/unit/

# Widget Tests  
flutter test test/widget/

# Integration Tests
flutter test integration_test/
```

## 4. 状態管理（Riverpod）

### よく使うパターン
```dart
// データ取得
@riverpod
Future<User> user(UserRef ref, String userId) async {
  return ref.watch(userRepositoryProvider).getUser(userId);
}

// 状態変更
@riverpod
class TodoList extends _$TodoList {
  @override
  List<Todo> build() => [];
  
  void addTodo(Todo todo) => state = [...state, todo];
}

// UIでの使用
class UserScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider('123'));
    
    return userAsync.when(
      data: (user) => Text(user.name),
      loading: () => CircularProgressIndicator(),
      error: (error, _) => Text('エラー: $error'),
    );
  }
}
```

詳細は [architecture.md](architecture.md) を参照。

## 5. エラーハンドリング

### UI層でのエラー表示
```dart
// AsyncValueを使用したエラー表示
return userAsync.when(
  data: (user) => UserWidget(user: user),
  loading: () => CircularProgressIndicator(),
  error: (error, _) => Text('エラー: $error'),
);
```

エラーハンドリングのアーキテクチャ詳細は [architecture.md](architecture.md#9-エラーハンドリング) を参照。

## 6. API連携

Retrofit + Dioを使用してAPI通信を行います。詳細は [tech-stack.md](tech-stack.md) を参照。

## 7. ナビゲーション

### よく使うパターン
```dart
// 画面遷移
context.push('/user/123');
context.pushReplacement('/login');
context.pop();

// パラメータ付き遷移
context.pushNamed('user', pathParameters: {'id': '123'});
```

## 8. データ保存

プロジェクトでは以下を使用します：
- **SharedPreferences**: 設定値
- **Hive**: オブジェクト保存  
- **Drift**: データベース

詳細は [tech-stack.md](tech-stack.md) を参照。

## 9. よくある作業

### テーマ変更
```dart
// lib/shared/themes/app_theme.dart で色を変更
final lightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
);
```

### デバッグ
```dart
// ログ出力（開発時のみ）
if (kDebugMode) print('Debug: $message');

// Widget Inspector（VS Code）
// Ctrl+Shift+P → "Flutter: Open Widget Inspector"
```

### パフォーマンス
- `const` コンストラクタを使う
- `Key` を適切に設定
- `dispose()` でリソース解放

```dart
@override
void dispose() {
  _controller.dispose(); // 必須
  super.dispose();
}
```

### ビルドエラー時
```bash
# 基本的な解決手順
mise run clean
```

## 10. AI開発支援

Claude Codeやその他AIツールを活用した効率的な開発について詳しくは、専用のガイドを参照してください：

**📖 [AI開発環境ガイド](ai-development.md)**
- Slash Commands活用
- Context Management  
- Flutter特化の開発パターン
- 実践的ワークフロー
- 高度な設定・自動化

## 11. 関連ドキュメント

- **環境構築**: [quick-start.md](quick-start.md)
- **アーキテクチャ**: [architecture.md](architecture.md)
- **テスト**: [testing.md](testing.md)
- **デプロイメント**: [deployment.md](deployment.md)
- **技術スタック**: [tech-stack.md](tech-stack.md)