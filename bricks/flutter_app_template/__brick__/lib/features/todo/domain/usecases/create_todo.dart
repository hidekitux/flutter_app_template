import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/core/usecases/usecase.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';
import 'package:fpdart/fpdart.dart';

class CreateTodo implements UseCase<Todo, CreateTodoParams> {
  final TodoRepository repository;

  CreateTodo(this.repository);

  @override
  Future<Either<Failure, Todo>> call(CreateTodoParams params) {
    return repository.createTodo(
      title: params.title,
      description: params.description,
      dueDate: params.dueDate,
      priority: params.priority,
      tags: params.tags,
    );
  }
}

class CreateTodoParams {
  final String title;
  final String? description;
  final DateTime? dueDate;
  final TodoPriority priority;
  final List<String> tags;

  CreateTodoParams({
    required this.title,
    this.description,
    this.dueDate,
    this.priority = TodoPriority.medium,
    this.tags = const [],
  });
}