import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/core/usecases/usecase.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetAllTodos implements UseCase<List<Todo>, NoParams> {
  final TodoRepository repository;

  GetAllTodos(this.repository);

  @override
  Future<Either<Failure, List<Todo>>> call(NoParams params) {
    return repository.getAllTodos();
  }
}