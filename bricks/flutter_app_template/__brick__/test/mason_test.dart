import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:{{package_name}}/app.dart';
import 'package:{{package_name}}/core/di/app_providers.dart';

void main() {
  testWidgets('Mason generated app widget test', (WidgetTester tester) async {
    // SharedPreferencesのモックを設定
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();

    // アプリをビルドしてフレームをトリガー
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
        child: const App(),
      ),
    );

    // 少し待つ
    await tester.pumpAndSettle();
    
    // アプリが起動することを確認
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('{{app_name}}'), findsOneWidget);
  });
}