# テストガイド

## 1. テスト実行

```bash
# 全テスト実行
flutter test

# カバレッジ付き
flutter test --coverage

# miseコマンド
mise run test
```

### カバレッジ設定
CI/CDで`very_good_coverage`を使用してカバレッジを強制：

```yaml
# .github/workflows/test.yml
- name: Check Coverage
  uses: VeryGoodOpenSource/very_good_coverage@v2
  with:
    path: '/coverage/lcov.info'
    min_coverage: 80
```

## 2. Unit Test（単体テスト）

### 基本構造
```dart
void main() {
  group('UserService', () {
    late UserService service;
    late MockRepository mockRepo;

    setUp(() {
      mockRepo = MockRepository();
      service = UserService(mockRepo);
    });

    test('should return user when found', () async {
      // Arrange
      const userId = 'test_id';
      final expectedUser = User(id: userId, name: 'Test');
      when(mockRepo.getUser(userId)).thenAnswer((_) async => expectedUser);

      // Act
      final result = await service.getUser(userId);

      // Assert
      expect(result, expectedUser);
      verify(mockRepo.getUser(userId)).called(1);
    });
  });
}
```

### Mock生成
```dart
@GenerateMocks([UserRepository])
void main() {}
```

`dart pub run build_runner build` でMock生成。

## 3. Widget Test

### Riverpod対応
```dart
Widget createTestWidget(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(home: child),
  );
}

testWidgets('should display user name', (tester) async {
  const testUser = User(id: '1', name: 'John');
  
  await tester.pumpWidget(
    createTestWidget(
      UserScreen(),
      overrides: [
        userProvider.overrideWith((ref) => AsyncValue.data(testUser)),
      ],
    ),
  );

  expect(find.text('John'), findsOneWidget);
});
```

## 4. よくある問題

### Mock関連エラー
```bash
dart pub run build_runner build --delete-conflicting-outputs
```

### テスト失敗時
```bash
flutter test test/unit/failing_test.dart -v
```

## 5. 関連ドキュメント

- **環境構築**: [quick-start.md](quick-start.md)
- **開発ガイド**: [development-guide.md](development-guide.md)