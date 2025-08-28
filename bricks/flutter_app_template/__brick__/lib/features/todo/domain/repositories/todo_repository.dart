import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:fpdart/fpdart.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<Todo>>> getAllTodos();
  
  Future<Either<Failure, Todo>> getTodoById(String id);
  
  Future<Either<Failure, Todo>> createTodo({
    required String title,
    String? description,
    DateTime? dueDate,
    TodoPriority priority = TodoPriority.medium,
    List<String> tags = const [],
  });
  
  Future<Either<Failure, Todo>> updateTodo(Todo todo);
  
  Future<Either<Failure, Unit>> deleteTodo(String id);
  
  Future<Either<Failure, Todo>> toggleTodoComplete(String id);
  
  Future<Either<Failure, List<Todo>>> getTodosByTag(String tag);
  
  Future<Either<Failure, List<Todo>>> getTodosByPriority(TodoPriority priority);
  
  Future<Either<Failure, List<Todo>>> getOverdueTodos();
  
  Future<Either<Failure, List<Todo>>> getTodayTodos();
  
  Stream<List<Todo>> watchAllTodos();
  
  Future<Either<Failure, Unit>> deleteCompletedTodos();
}