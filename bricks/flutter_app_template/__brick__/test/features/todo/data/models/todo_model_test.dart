import 'package:flutter_test/flutter_test.dart';
import 'package:{{package_name}}/features/todo/data/models/todo_model.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';

void main() {
  group('TodoModel', () {
    final now = DateTime(2025, 1, 20, 10, 30);
    final dueDate = DateTime(2025, 1, 27, 15, 0);
    
    final tTodoModel = TodoModel(
      id: 'test-id',
      title: 'Test Todo',
      description: 'Test Description',
      isCompleted: false,
      createdAt: now,
      completedAt: null,
      dueDate: dueDate,
      priority: TodoPriority.high,
      tags: ['work', 'important'],
    );

    final tJson = {
      'id': 'test-id',
      'title': 'Test Todo',
      'description': 'Test Description',
      'isCompleted': false,
      'createdAt': now.toIso8601String(),
      'completedAt': null,
      'dueDate': dueDate.toIso8601String(),
      'priority': 'high',
      'tags': ['work', 'important'],
    };

    group('fromJson', () {
      test('should return a valid model when JSON is complete', () {
        final result = TodoModel.fromJson(tJson);

        expect(result.id, 'test-id');
        expect(result.title, 'Test Todo');
        expect(result.description, 'Test Description');
        expect(result.isCompleted, false);
        expect(result.createdAt, now);
        expect(result.completedAt, null);
        expect(result.dueDate, dueDate);
        expect(result.priority, TodoPriority.high);
        expect(result.tags, ['work', 'important']);
      });

      test('should handle null optional fields', () {
        final minimalJson = {
          'id': 'test-id',
          'title': 'Test Todo',
          'description': null,
          'isCompleted': false,
          'createdAt': now.toIso8601String(),
          'completedAt': null,
          'dueDate': null,
          'priority': 'medium',
          'tags': <String>[],
        };

        final result = TodoModel.fromJson(minimalJson);

        expect(result.id, 'test-id');
        expect(result.title, 'Test Todo');
        expect(result.description, null);
        expect(result.isCompleted, false);
        expect(result.createdAt, now);
        expect(result.completedAt, null);
        expect(result.dueDate, null);
        expect(result.priority, TodoPriority.medium);
        expect(result.tags, isEmpty);
      });

      test('should handle completed todo with completedAt', () {
        final completedJson = {
          'id': 'test-id',
          'title': 'Completed Todo',
          'description': null,
          'isCompleted': true,
          'createdAt': now.toIso8601String(),
          'completedAt': now.add(const Duration(hours: 2)).toIso8601String(),
          'dueDate': null,
          'priority': 'low',
          'tags': <String>[],
        };

        final result = TodoModel.fromJson(completedJson);

        expect(result.isCompleted, true);
        expect(result.completedAt, now.add(const Duration(hours: 2)));
      });
    });

    group('toJson', () {
      test('should return a JSON map containing proper data', () {
        final result = tTodoModel.toJson();

        expect(result['id'], 'test-id');
        expect(result['title'], 'Test Todo');
        expect(result['description'], 'Test Description');
        expect(result['isCompleted'], false);
        expect(result['createdAt'], now.toIso8601String());
        expect(result['completedAt'], null);
        expect(result['dueDate'], dueDate.toIso8601String());
        expect(result['priority'], 'high');
        expect(result['tags'], ['work', 'important']);
      });

      test('should handle null fields in JSON', () {
        final minimalModel = TodoModel(
          id: 'test-id',
          title: 'Test Todo',
          description: null,
          isCompleted: false,
          createdAt: now,
          completedAt: null,
          dueDate: null,
          priority: TodoPriority.medium,
          tags: [],
        );

        final result = minimalModel.toJson();

        expect(result['description'], null);
        expect(result['completedAt'], null);
        expect(result['dueDate'], null);
        expect(result['tags'], isEmpty);
      });
    });

    group('fromEntity', () {
      test('should create TodoModel from Todo entity', () {
        final todo = Todo(
          id: 'entity-id',
          title: 'Entity Todo',
          description: 'Entity Description',
          isCompleted: true,
          createdAt: now,
          completedAt: now.add(const Duration(hours: 1)),
          dueDate: dueDate,
          priority: TodoPriority.urgent,
          tags: ['urgent', 'bug'],
        );

        final result = TodoModel.fromEntity(todo);

        expect(result.id, 'entity-id');
        expect(result.title, 'Entity Todo');
        expect(result.description, 'Entity Description');
        expect(result.isCompleted, true);
        expect(result.createdAt, now);
        expect(result.completedAt, now.add(const Duration(hours: 1)));
        expect(result.dueDate, dueDate);
        expect(result.priority, TodoPriority.urgent);
        expect(result.tags, ['urgent', 'bug']);
      });
    });

    group('toEntity', () {
      test('should convert TodoModel to Todo entity', () {
        final result = tTodoModel.toEntity();

        expect(result, isA<Todo>());
        expect(result.id, 'test-id');
        expect(result.title, 'Test Todo');
        expect(result.description, 'Test Description');
        expect(result.isCompleted, false);
        expect(result.createdAt, now);
        expect(result.completedAt, null);
        expect(result.dueDate, dueDate);
        expect(result.priority, TodoPriority.high);
        expect(result.tags, ['work', 'important']);
      });
    });

    group('Priority enum serialization', () {
      test('should serialize all priority levels correctly', () {
        final priorities = [
          TodoPriority.low,
          TodoPriority.medium,
          TodoPriority.high,
          TodoPriority.urgent,
        ];

        final expectedStrings = ['low', 'medium', 'high', 'urgent'];

        for (var i = 0; i < priorities.length; i++) {
          final model = TodoModel(
            id: 'test',
            title: 'Test',
            description: null,
            isCompleted: false,
            createdAt: now,
            completedAt: null,
            dueDate: null,
            priority: priorities[i],
            tags: [],
          );

          final json = model.toJson();
          expect(json['priority'], expectedStrings[i]);
        }
      });
    });
  });
}