# Flutter App Template - アーキテクチャ概要

## 1. プロジェクト概要

### ビジョン
個人開発者が迅速に高品質なFlutterアプリケーションを構築できるようにするBattery-includedテンプレート

### 主要な特徴
- **小規模スタート、大規模対応**: 個人開発から始めても、将来的なスケールに対応可能
- **Battery-included**: 必要な機能が最初から組み込まれている
- **AI-first開発環境**: AIツール（Claude, GitHub Copilot等）が効率的に開発できる環境
- **拡張性重視**: 機能を簡単に追加・削除できる柔軟な構造

### 関連ドキュメント
- [技術スタック](./tech-stack.md): 使用する技術とパッケージの詳細
- [開発ガイド](./development-guide.md): 日常の開発フロー
- [セットアップ](./quick-start.md): 開発環境のセットアップとAI支援ツール

## 2. アーキテクチャパターン

### Clean Architecture + MVVM + Feature-based Structure

Clean ArchitectureとMVVMパターンの組み合わせを採用します。これにより、プレゼンテーション層、ドメイン層、データ層の明確な分離が実現され、変更の影響を最小化できます。
```
lib/
├── core/                      # コア機能（共通で使用される機能）
│   ├── di/                    # 依存性注入
│   ├── error/                 # エラーハンドリング
│   ├── network/               # ネットワーク層
│   ├── constants/             # 定数
│   └── utils/                 # ユーティリティ
│
├── features/                  # 機能別モジュール
│   ├── auth/                  # 認証機能
│   │   ├── domain/            # ビジネスロジック
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   ├── data/              # データ層
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   └── presentation/      # プレゼンテーション層
│   │       ├── screens/
│   │       ├── widgets/
│   │       └── providers/
│   │
│   ├── profile/               # プロフィール管理
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   │
│   └── settings/              # アプリ設定
│       ├── domain/
│       ├── data/
│       └── presentation/
│
├── shared/                    # 共有コンポーネント
│   ├── widgets/               # 共通ウィジェット
│   ├── themes/                # テーマ
│   └── extensions/            # 拡張機能
│
└── app.dart                   # アプリケーションエントリーポイント
```

## 3. 基本構造

シンプルな機能ベースの構造で始め、必要に応じて拡張していきます。

## 4. 機能モジュール

各機能は`lib/features/`配下に独立したフォルダとして管理します。

## 5. データフロー

Widget → Provider → Repository → API/DB のシンプルなフローで始めます。

## 6. 状態管理

### Riverpodによる依存性注入（自動生成）
```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 型定義
class User {
  final String id;
  final String name;
  final String email;
  
  const User({
    required this.id,
    required this.name,
    required this.email,
  });
}

// Repository抽象クラス
abstract class AuthRepository {
  Future<User> signIn(String email, String password);
}

// UseCase
class SignInUseCase {
  final AuthRepository repository;
  
  SignInUseCase(this.repository);
  
  Future<User> call(String email, String password) {
    return repository.signIn(email, password);
  }
}

// Provider定義（自動生成）
@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl(
    apiClient: ref.watch(authApiClientProvider),
    storage: ref.watch(secureStorageProvider),
  );
}

@riverpod  
SignInUseCase signInUseCase(SignInUseCaseRef ref) {
  return SignInUseCase(ref.watch(authRepositoryProvider));
}

// ViewModel（自動生成）
@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AsyncValue<User?> build() => const AsyncValue.data(null);
  
  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return ref.read(signInUseCaseProvider).call(email, password);
    });
  }
}
```

## 7. 設計原則

### プロジェクト固有原則
- **個人開発者向け**: MVPから段階的にスケール
- **AI-first**: AIツールが理解しやすい構造
- **コード生成中心**: build_runnerによるボイラープレート削減
- **型安全性**: アノテーション駆動による自動型生成
- **簡単セットアップ**: 認証・課金・広告・アナリティクスの簡単導入ガイド

## 8. 機能拡張

新機能は`lib/features/`配下に独立したモジュールとして追加します：

```bash
# 新機能の追加
mkdir -p lib/features/new_feature/{domain,data,presentation}
```

## 9. エラーハンドリング

Riverpodの`AsyncValue`を使用してエラー状態を管理します：

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

// カスタム例外
class UserNotFoundException implements Exception {
  final String userId;
  UserNotFoundException(this.userId);
}

// Repository: 例外をそのまま投げる
abstract class UserRepository {
  Future<User> getUser(String id);
}

class UserRepositoryImpl implements UserRepository {
  final ApiClient apiClient;
  
  UserRepositoryImpl(this.apiClient);
  
  @override
  Future<User> getUser(String id) async {
    final response = await apiClient.getUser(id);
    if (response.statusCode == 404) {
      throw UserNotFoundException(id);
    }
    return response.data;
  }
}

// Provider: 例外は自動的にAsyncValue.errorに変換
@riverpod
Future<User> user(UserRef ref, String userId) {
  return ref.watch(userRepositoryProvider).getUser(userId);
}
```
