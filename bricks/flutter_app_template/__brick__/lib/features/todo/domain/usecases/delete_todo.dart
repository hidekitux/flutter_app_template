import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/core/usecases/usecase.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteTodo implements UseCase<Unit, String> {
  final TodoRepository repository;

  DeleteTodo(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String todoId) {
    return repository.deleteTodo(todoId);
  }
}