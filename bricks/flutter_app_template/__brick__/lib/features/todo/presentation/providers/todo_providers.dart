import 'package:{{package_name}}/core/di/app_providers.dart';
import 'package:{{package_name}}/features/todo/data/datasources/todo_local_datasource.dart';
import 'package:{{package_name}}/features/todo/data/repositories/todo_repository_impl.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/domain/repositories/todo_repository.dart';
import 'package:{{package_name}}/features/todo/domain/usecases/create_todo.dart';
import 'package:{{package_name}}/features/todo/domain/usecases/delete_todo.dart';
import 'package:{{package_name}}/features/todo/domain/usecases/get_all_todos.dart';
import 'package:{{package_name}}/features/todo/domain/usecases/toggle_todo_complete.dart';
import 'package:{{package_name}}/features/todo/domain/usecases/update_todo.dart';
import 'package:{{package_name}}/features/todo/domain/usecases/watch_all_todos.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'todo_providers.g.dart';

@riverpod
TodoLocalDataSource todoLocalDataSource(TodoLocalDataSourceRef ref) {
  final sharedPreferences = ref.watch(sharedPreferencesProvider);
  return TodoLocalDataSourceImpl(sharedPreferences: sharedPreferences);
}

@riverpod
TodoRepository todoRepository(TodoRepositoryRef ref) {
  final localDataSource = ref.watch(todoLocalDataSourceProvider);
  return TodoRepositoryImpl(localDataSource: localDataSource);
}

@riverpod
GetAllTodos getAllTodos(GetAllTodosRef ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return GetAllTodos(repository);
}

@riverpod
CreateTodo createTodo(CreateTodoRef ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return CreateTodo(repository);
}

@riverpod
UpdateTodo updateTodo(UpdateTodoRef ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return UpdateTodo(repository);
}

@riverpod
DeleteTodo deleteTodo(DeleteTodoRef ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return DeleteTodo(repository);
}

@riverpod
ToggleTodoComplete toggleTodoComplete(ToggleTodoCompleteRef ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return ToggleTodoComplete(repository);
}

@riverpod
WatchAllTodos watchAllTodos(WatchAllTodosRef ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return WatchAllTodos(repository);
}

@riverpod
Stream<List<Todo>> todosStream(TodosStreamRef ref) {
  final watchAllTodos = ref.watch(watchAllTodosProvider);
  return watchAllTodos();
}

@riverpod
Future<List<Todo>> filterTodos(
  FilterTodosRef ref, {
  TodoFilter filter = TodoFilter.all,
}) async {
  final repository = ref.watch(todoRepositoryProvider);
  
  switch (filter) {
    case TodoFilter.all:
      final result = await repository.getAllTodos();
      return result.fold((l) => [], (r) => r);
    case TodoFilter.active:
      final result = await repository.getAllTodos();
      return result.fold(
        (l) => [],
        (todos) => todos.where((todo) => !todo.isCompleted).toList(),
      );
    case TodoFilter.completed:
      final result = await repository.getAllTodos();
      return result.fold(
        (l) => [],
        (todos) => todos.where((todo) => todo.isCompleted).toList(),
      );
    case TodoFilter.today:
      final result = await repository.getTodayTodos();
      return result.fold((l) => [], (r) => r);
    case TodoFilter.overdue:
      final result = await repository.getOverdueTodos();
      return result.fold((l) => [], (r) => r);
  }
}

enum TodoFilter {
  all,
  active,
  completed,
  today,
  overdue,
}