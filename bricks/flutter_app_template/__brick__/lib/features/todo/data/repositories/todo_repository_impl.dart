import 'package:{{package_name}}/core/error/exceptions.dart';
import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/features/todo/data/datasources/todo_local_datasource.dart';
import 'package:{{package_name}}/features/todo/data/models/todo_model.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalDataSource localDataSource;
  final Uuid uuid = const Uuid();

  TodoRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Todo>>> getAllTodos() async {
    try {
      final todoModels = await localDataSource.getAllTodos();
      final todos = todoModels.map((model) => model.toEntity()).toList();
      return Right(todos);
    } on CacheException {
      return const Left(CacheFailure('Failed to load todos'));
    }
  }

  @override
  Future<Either<Failure, Todo>> getTodoById(String id) async {
    try {
      final todoModel = await localDataSource.getTodoById(id);
      return Right(todoModel.toEntity());
    } on CacheException {
      return const Left(CacheFailure('Todo not found'));
    }
  }

  @override
  Future<Either<Failure, Todo>> createTodo({
    required String title,
    String? description,
    DateTime? dueDate,
    TodoPriority priority = TodoPriority.medium,
    List<String> tags = const [],
  }) async {
    try {
      final todo = Todo(
        id: uuid.v4(),
        title: title,
        description: description,
        isCompleted: false,
        createdAt: DateTime.now(),
        dueDate: dueDate,
        priority: priority,
        tags: tags,
      );
      
      final todoModel = TodoModel.fromEntity(todo);
      final savedModel = await localDataSource.createTodo(todoModel);
      return Right(savedModel.toEntity());
    } on CacheException {
      return const Left(CacheFailure('Failed to create todo'));
    }
  }

  @override
  Future<Either<Failure, Todo>> updateTodo(Todo todo) async {
    try {
      final todoModel = TodoModel.fromEntity(todo);
      final updatedModel = await localDataSource.updateTodo(todoModel);
      return Right(updatedModel.toEntity());
    } on CacheException {
      return const Left(CacheFailure('Failed to update todo'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteTodo(String id) async {
    try {
      await localDataSource.deleteTodo(id);
      return const Right(unit);
    } on CacheException {
      return const Left(CacheFailure('Failed to delete todo'));
    }
  }

  @override
  Future<Either<Failure, Todo>> toggleTodoComplete(String id) async {
    try {
      final todoModel = await localDataSource.getTodoById(id);
      final updatedTodo = todoModel.toEntity().copyWith(
        isCompleted: !todoModel.isCompleted,
        completedAt: !todoModel.isCompleted ? DateTime.now() : null,
      );
      
      final updatedModel = await localDataSource.updateTodo(
        TodoModel.fromEntity(updatedTodo),
      );
      return Right(updatedModel.toEntity());
    } on CacheException {
      return const Left(CacheFailure('Failed to toggle todo'));
    }
  }

  @override
  Future<Either<Failure, List<Todo>>> getTodosByTag(String tag) async {
    try {
      final todoModels = await localDataSource.getAllTodos();
      final todos = todoModels
          .where((model) => model.tags.contains(tag))
          .map((model) => model.toEntity())
          .toList();
      return Right(todos);
    } on CacheException {
      return const Left(CacheFailure('Failed to load todos by tag'));
    }
  }

  @override
  Future<Either<Failure, List<Todo>>> getTodosByPriority(TodoPriority priority) async {
    try {
      final todoModels = await localDataSource.getAllTodos();
      final todos = todoModels
          .where((model) => model.priority == priority)
          .map((model) => model.toEntity())
          .toList();
      return Right(todos);
    } on CacheException {
      return const Left(CacheFailure('Failed to load todos by priority'));
    }
  }

  @override
  Future<Either<Failure, List<Todo>>> getOverdueTodos() async {
    try {
      final todoModels = await localDataSource.getAllTodos();
      final todos = todoModels
          .map((model) => model.toEntity())
          .where((todo) => todo.isOverdue)
          .toList();
      return Right(todos);
    } on CacheException {
      return const Left(CacheFailure('Failed to load overdue todos'));
    }
  }

  @override
  Future<Either<Failure, List<Todo>>> getTodayTodos() async {
    try {
      final todoModels = await localDataSource.getAllTodos();
      final todos = todoModels
          .map((model) => model.toEntity())
          .where((todo) => todo.isDueToday)
          .toList();
      return Right(todos);
    } on CacheException {
      return const Left(CacheFailure('Failed to load today todos'));
    }
  }

  @override
  Stream<List<Todo>> watchAllTodos() {
    return localDataSource.watchAllTodos().map(
      (models) => models.map((model) => model.toEntity()).toList(),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteCompletedTodos() async {
    try {
      final todoModels = await localDataSource.getAllTodos();
      final incompleteTodos = todoModels.where((model) => !model.isCompleted).toList();
      
      for (final model in todoModels) {
        if (model.isCompleted) {
          await localDataSource.deleteTodo(model.id);
        }
      }
      
      return const Right(unit);
    } on CacheException {
      return const Left(CacheFailure('Failed to delete completed todos'));
    }
  }
}