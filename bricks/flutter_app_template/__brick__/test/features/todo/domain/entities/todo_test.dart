import 'package:flutter_test/flutter_test.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';

void main() {
  group('Todo Entity', () {
    test('should create a Todo with default values', () {
      final todo = Todo(
        id: '1',
        title: 'Test Todo',
        isCompleted: false,
        createdAt: DateTime(2025, 1, 1),
      );

      expect(todo.id, '1');
      expect(todo.title, 'Test Todo');
      expect(todo.description, isNull);
      expect(todo.isCompleted, false);
      expect(todo.priority, TodoPriority.medium);
      expect(todo.tags, isEmpty);
      expect(todo.dueDate, isNull);
      expect(todo.completedAt, isNull);
    });

    test('should correctly identify overdue todos', () {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final tomorrow = now.add(const Duration(days: 1));

      final overdueTodo = Todo(
        id: '1',
        title: 'Overdue Todo',
        isCompleted: false,
        createdAt: now,
        dueDate: yesterday,
      );

      final upcomingTodo = Todo(
        id: '2',
        title: 'Upcoming Todo',
        isCompleted: false,
        createdAt: now,
        dueDate: tomorrow,
      );

      final completedOverdueTodo = Todo(
        id: '3',
        title: 'Completed Overdue Todo',
        isCompleted: true,
        createdAt: now,
        dueDate: yesterday,
        completedAt: now,
      );

      expect(overdueTodo.isOverdue, true);
      expect(upcomingTodo.isOverdue, false);
      expect(completedOverdueTodo.isOverdue, false);
    });

    test('should correctly identify today todos', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 12, 0);
      final tomorrow = today.add(const Duration(days: 1));

      final todayTodo = Todo(
        id: '1',
        title: 'Today Todo',
        isCompleted: false,
        createdAt: now,
        dueDate: today,
      );

      final tomorrowTodo = Todo(
        id: '2',
        title: 'Tomorrow Todo',
        isCompleted: false,
        createdAt: now,
        dueDate: tomorrow,
      );

      final completedTodayTodo = Todo(
        id: '3',
        title: 'Completed Today Todo',
        isCompleted: true,
        createdAt: now,
        dueDate: today,
        completedAt: now,
      );

      expect(todayTodo.isDueToday, true);
      expect(tomorrowTodo.isDueToday, false);
      expect(completedTodayTodo.isDueToday, false);
    });

    test('should create Todo with all properties', () {
      final now = DateTime.now();
      final dueDate = now.add(const Duration(days: 7));
      
      final todo = Todo(
        id: 'test-id',
        title: 'Complete Todo',
        description: 'This is a complete todo with all properties',
        isCompleted: false,
        createdAt: now,
        dueDate: dueDate,
        priority: TodoPriority.high,
        tags: ['work', 'important'],
      );

      expect(todo.id, 'test-id');
      expect(todo.title, 'Complete Todo');
      expect(todo.description, 'This is a complete todo with all properties');
      expect(todo.isCompleted, false);
      expect(todo.createdAt, now);
      expect(todo.dueDate, dueDate);
      expect(todo.priority, TodoPriority.high);
      expect(todo.tags, ['work', 'important']);
      expect(todo.completedAt, isNull);
    });

    test('should handle null dueDate correctly', () {
      final todo = Todo(
        id: '1',
        title: 'No Due Date Todo',
        isCompleted: false,
        createdAt: DateTime.now(),
      );

      expect(todo.isOverdue, false);
      expect(todo.isDueToday, false);
    });
  });

  group('TodoPriority', () {
    test('should have correct priority values', () {
      expect(TodoPriority.values.length, 4);
      expect(TodoPriority.values, contains(TodoPriority.low));
      expect(TodoPriority.values, contains(TodoPriority.medium));
      expect(TodoPriority.values, contains(TodoPriority.high));
      expect(TodoPriority.values, contains(TodoPriority.urgent));
    });
  });
}