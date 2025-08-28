import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';

class WatchAllTodos {
  final TodoRepository repository;

  WatchAllTodos(this.repository);

  Stream<List<Todo>> call() {
    return repository.watchAllTodos();
  }
}