import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';
import 'package:{{package_name}}/features/todo/domain/usecases/create_todo.dart';

import 'create_todo_test.mocks.dart';

@GenerateMocks([TodoRepository])
void main() {
  late CreateTodo usecase;
  late MockTodoRepository mockTodoRepository;

  setUp(() {
    mockTodoRepository = MockTodoRepository();
    usecase = CreateTodo(mockTodoRepository);
  });

  group('CreateTodo UseCase', () {
    final tTodo = Todo(
      id: '1',
      title: 'Test Todo',
      description: 'Test Description',
      isCompleted: false,
      createdAt: DateTime.now(),
      priority: TodoPriority.medium,
      tags: ['test'],
    );

    test('should create a todo through the repository', () async {
      when(mockTodoRepository.createTodo(
        title: anyNamed('title'),
        description: anyNamed('description'),
        dueDate: anyNamed('dueDate'),
        priority: anyNamed('priority'),
        tags: anyNamed('tags'),
      )).thenAnswer((_) async => Right(tTodo));

      final params = CreateTodoParams(
        title: 'Test Todo',
        description: 'Test Description',
        priority: TodoPriority.medium,
        tags: ['test'],
      );

      final result = await usecase(params);

      expect(result, Right(tTodo));
      verify(mockTodoRepository.createTodo(
        title: 'Test Todo',
        description: 'Test Description',
        dueDate: null,
        priority: TodoPriority.medium,
        tags: ['test'],
      ));
      verifyNoMoreInteractions(mockTodoRepository);
    });

    test('should return failure when repository fails', () async {
      const failure = CacheFailure('Failed to create todo');
      
      when(mockTodoRepository.createTodo(
        title: anyNamed('title'),
        description: anyNamed('description'),
        dueDate: anyNamed('dueDate'),
        priority: anyNamed('priority'),
        tags: anyNamed('tags'),
      )).thenAnswer((_) async => const Left(failure));

      final params = CreateTodoParams(
        title: 'Test Todo',
      );

      final result = await usecase(params);

      expect(result, const Left(failure));
      verify(mockTodoRepository.createTodo(
        title: 'Test Todo',
        description: null,
        dueDate: null,
        priority: TodoPriority.medium,
        tags: const [],
      ));
      verifyNoMoreInteractions(mockTodoRepository);
    });

    test('should create todo with due date', () async {
      final dueDate = DateTime.now().add(const Duration(days: 7));
      
      when(mockTodoRepository.createTodo(
        title: anyNamed('title'),
        description: anyNamed('description'),
        dueDate: anyNamed('dueDate'),
        priority: anyNamed('priority'),
        tags: anyNamed('tags'),
      )).thenAnswer((_) async => Right(tTodo));

      final params = CreateTodoParams(
        title: 'Test Todo',
        dueDate: dueDate,
        priority: TodoPriority.high,
      );

      final result = await usecase(params);

      expect(result, Right(tTodo));
      verify(mockTodoRepository.createTodo(
        title: 'Test Todo',
        description: null,
        dueDate: dueDate,
        priority: TodoPriority.high,
        tags: const [],
      ));
    });
  });
}