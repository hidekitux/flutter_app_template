import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/core/usecases/usecase.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';
import 'package:fpdart/fpdart.dart';

class ToggleTodoComplete implements UseCase<Todo, String> {
  final TodoRepository repository;

  ToggleTodoComplete(this.repository);

  @override
  Future<Either<Failure, Todo>> call(String todoId) {
    return repository.toggleTodoComplete(todoId);
  }
}