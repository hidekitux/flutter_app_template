import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/core/usecases/usecase.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';
import 'package:fpdart/fpdart.dart';

class UpdateTodo implements UseCase<Todo, Todo> {
  final TodoRepository repository;

  UpdateTodo(this.repository);

  @override
  Future<Either<Failure, Todo>> call(Todo todo) {
    return repository.updateTodo(todo);
  }
}