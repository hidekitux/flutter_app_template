import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';

class TestHelper {
  static Widget createTestableWidget({
    required Widget child,
    List<Override> overrides = const [],
  }) {
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        home: child,
      ),
    );
  }

  static Future<SharedPreferences> mockSharedPreferences({
    Map<String, Object> values = const {},
  }) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  static Todo createTestTodo({
    String id = 'test-id',
    String title = 'Test Todo',
    String? description,
    bool isCompleted = false,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? dueDate,
    TodoPriority priority = TodoPriority.medium,
    List<String> tags = const [],
  }) {
    return Todo(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      createdAt: createdAt ?? DateTime.now(),
      completedAt: completedAt,
      dueDate: dueDate,
      priority: priority,
      tags: tags,
    );
  }

  static List<Todo> createTestTodoList() {
    final now = DateTime.now();
    return [
      createTestTodo(
        id: '1',
        title: 'Active Todo',
        description: 'This is an active todo',
        isCompleted: false,
        dueDate: now.add(const Duration(days: 7)),
        priority: TodoPriority.high,
        tags: ['work'],
      ),
      createTestTodo(
        id: '2',
        title: 'Completed Todo',
        isCompleted: true,
        completedAt: now,
        priority: TodoPriority.low,
      ),
      createTestTodo(
        id: '3',
        title: 'Overdue Todo',
        isCompleted: false,
        dueDate: now.subtract(const Duration(days: 1)),
        priority: TodoPriority.urgent,
        tags: ['urgent'],
      ),
      createTestTodo(
        id: '4',
        title: 'Today Todo',
        isCompleted: false,
        dueDate: DateTime(now.year, now.month, now.day, 12, 0),
        priority: TodoPriority.medium,
        tags: ['personal'],
      ),
    ];
  }
}