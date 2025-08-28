import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:{{package_name}}/core/error/exceptions.dart';
import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/features/todo/data/datasources/todo_local_datasource.dart';
import 'package:{{package_name}}/features/todo/data/models/todo_model.dart';
import 'package:{{package_name}}/features/todo/data/repositories/todo_repository_impl.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';

import 'todo_repository_impl_test.mocks.dart';

@GenerateMocks([TodoLocalDataSource])
void main() {
  late TodoRepositoryImpl repository;
  late MockTodoLocalDataSource mockLocalDataSource;

  setUp(() {
    mockLocalDataSource = MockTodoLocalDataSource();
    repository = TodoRepositoryImpl(localDataSource: mockLocalDataSource);
  });

  group('getAllTodos', () {
    final tTodoModels = [
      TodoModel(
        id: '1',
        title: 'Test Todo 1',
        description: 'Description 1',
        isCompleted: false,
        createdAt: DateTime.now(),
        completedAt: null,
        dueDate: null,
        priority: TodoPriority.medium,
        tags: [],
      ),
      TodoModel(
        id: '2',
        title: 'Test Todo 2',
        description: 'Description 2',
        isCompleted: true,
        createdAt: DateTime.now(),
        completedAt: DateTime.now(),
        dueDate: null,
        priority: TodoPriority.high,
        tags: ['work'],
      ),
    ];

    test('should return todos when the call to local data source is successful', () async {
      when(mockLocalDataSource.getAllTodos())
          .thenAnswer((_) async => tTodoModels);

      final result = await repository.getAllTodos();

      verify(mockLocalDataSource.getAllTodos());
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (todos) {
          expect(todos.length, 2);
          expect(todos[0].id, '1');
          expect(todos[1].id, '2');
        },
      );
    });

    test('should return CacheFailure when the call to local data source throws CacheException', () async {
      when(mockLocalDataSource.getAllTodos())
          .thenThrow(CacheException());

      final result = await repository.getAllTodos();

      verify(mockLocalDataSource.getAllTodos());
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<CacheFailure>()),
        (todos) => fail('Should not return todos'),
      );
    });
  });

  group('createTodo', () {
    test('should create a new todo and return it', () async {
      final tTodoModel = TodoModel(
        id: 'generated-id',
        title: 'New Todo',
        description: 'New Description',
        isCompleted: false,
        createdAt: DateTime.now(),
        completedAt: null,
        dueDate: null,
        priority: TodoPriority.medium,
        tags: ['test'],
      );

      when(mockLocalDataSource.createTodo(any))
          .thenAnswer((_) async => tTodoModel);

      final result = await repository.createTodo(
        title: 'New Todo',
        description: 'New Description',
        tags: ['test'],
      );

      verify(mockLocalDataSource.createTodo(any));
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (todo) {
          expect(todo.title, 'New Todo');
          expect(todo.description, 'New Description');
          expect(todo.tags, ['test']);
        },
      );
    });

    test('should return CacheFailure when creation fails', () async {
      when(mockLocalDataSource.createTodo(any))
          .thenThrow(CacheException());

      final result = await repository.createTodo(
        title: 'New Todo',
      );

      verify(mockLocalDataSource.createTodo(any));
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<CacheFailure>()),
        (todo) => fail('Should not return todo'),
      );
    });
  });

  group('toggleTodoComplete', () {
    final tTodoModel = TodoModel(
      id: '1',
      title: 'Test Todo',
      description: 'Description',
      isCompleted: false,
      createdAt: DateTime.now(),
      completedAt: null,
      dueDate: null,
      priority: TodoPriority.medium,
      tags: [],
    );

    test('should toggle todo completion status', () async {
      final completedModel = tTodoModel.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );

      when(mockLocalDataSource.getTodoById('1'))
          .thenAnswer((_) async => tTodoModel);
      when(mockLocalDataSource.updateTodo(any))
          .thenAnswer((_) async => completedModel);

      final result = await repository.toggleTodoComplete('1');

      verify(mockLocalDataSource.getTodoById('1'));
      verify(mockLocalDataSource.updateTodo(any));
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (todo) {
          expect(todo.isCompleted, true);
          expect(todo.completedAt, isNotNull);
        },
      );
    });

    test('should return CacheFailure when toggle fails', () async {
      when(mockLocalDataSource.getTodoById('1'))
          .thenThrow(CacheException());

      final result = await repository.toggleTodoComplete('1');

      verify(mockLocalDataSource.getTodoById('1'));
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<CacheFailure>()),
        (todo) => fail('Should not return todo'),
      );
    });
  });

  group('deleteTodo', () {
    test('should delete todo successfully', () async {
      when(mockLocalDataSource.deleteTodo('1'))
          .thenAnswer((_) async => Future.value());

      final result = await repository.deleteTodo('1');

      verify(mockLocalDataSource.deleteTodo('1'));
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (unit) => expect(unit, unit),
      );
    });

    test('should return CacheFailure when deletion fails', () async {
      when(mockLocalDataSource.deleteTodo('1'))
          .thenThrow(CacheException());

      final result = await repository.deleteTodo('1');

      verify(mockLocalDataSource.deleteTodo('1'));
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<CacheFailure>()),
        (unit) => fail('Should not return unit'),
      );
    });
  });

  group('filtered queries', () {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final today = DateTime(now.year, now.month, now.day, 12, 0);
    
    final tTodoModels = [
      TodoModel(
        id: '1',
        title: 'Overdue Todo',
        description: null,
        isCompleted: false,
        createdAt: now,
        completedAt: null,
        dueDate: yesterday,
        priority: TodoPriority.high,
        tags: ['urgent'],
      ),
      TodoModel(
        id: '2',
        title: 'Today Todo',
        description: null,
        isCompleted: false,
        createdAt: now,
        completedAt: null,
        dueDate: today,
        priority: TodoPriority.medium,
        tags: ['work'],
      ),
      TodoModel(
        id: '3',
        title: 'Completed Todo',
        description: null,
        isCompleted: true,
        createdAt: now,
        completedAt: now,
        dueDate: null,
        priority: TodoPriority.low,
        tags: ['work'],
      ),
    ];

    test('should return overdue todos', () async {
      when(mockLocalDataSource.getAllTodos())
          .thenAnswer((_) async => tTodoModels);

      final result = await repository.getOverdueTodos();

      verify(mockLocalDataSource.getAllTodos());
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (todos) {
          expect(todos.length, 1);
          expect(todos[0].id, '1');
        },
      );
    });

    test('should return today todos', () async {
      when(mockLocalDataSource.getAllTodos())
          .thenAnswer((_) async => tTodoModels);

      final result = await repository.getTodayTodos();

      verify(mockLocalDataSource.getAllTodos());
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (todos) {
          expect(todos.length, 1);
          expect(todos[0].id, '2');
        },
      );
    });

    test('should return todos by tag', () async {
      when(mockLocalDataSource.getAllTodos())
          .thenAnswer((_) async => tTodoModels);

      final result = await repository.getTodosByTag('work');

      verify(mockLocalDataSource.getAllTodos());
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (todos) {
          expect(todos.length, 2);
          expect(todos[0].id, '2');
          expect(todos[1].id, '3');
        },
      );
    });

    test('should return todos by priority', () async {
      when(mockLocalDataSource.getAllTodos())
          .thenAnswer((_) async => tTodoModels);

      final result = await repository.getTodosByPriority(TodoPriority.high);

      verify(mockLocalDataSource.getAllTodos());
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (todos) {
          expect(todos.length, 1);
          expect(todos[0].id, '1');
        },
      );
    });
  });
}