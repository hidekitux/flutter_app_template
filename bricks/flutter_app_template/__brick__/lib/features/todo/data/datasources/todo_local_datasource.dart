import 'dart:async';
import 'dart:convert';

import 'package:{{package_name}}/features/todo/data/models/todo_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class TodoLocalDataSource {
  Future<List<TodoModel>> getAllTodos();
  Future<TodoModel> getTodoById(String id);
  Future<TodoModel> createTodo(TodoModel todo);
  Future<TodoModel> updateTodo(TodoModel todo);
  Future<void> deleteTodo(String id);
  Stream<List<TodoModel>> watchAllTodos();
}

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  static const String _todosKey = 'todos';
  final SharedPreferences sharedPreferences;
  final _todosStreamController = StreamController<List<TodoModel>>.broadcast();

  TodoLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<TodoModel>> getAllTodos() async {
    final todosJson = sharedPreferences.getString(_todosKey);
    if (todosJson == null) {
      return [];
    }
    
    final List<dynamic> decodedList = json.decode(todosJson);
    return decodedList
        .map((json) => TodoModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TodoModel> getTodoById(String id) async {
    final todos = await getAllTodos();
    return todos.firstWhere(
      (todo) => todo.id == id,
      orElse: () => throw Exception('Todo not found'),
    );
  }

  @override
  Future<TodoModel> createTodo(TodoModel todo) async {
    final todos = await getAllTodos();
    todos.add(todo);
    await _saveTodos(todos);
    _todosStreamController.add(todos);
    return todo;
  }

  @override
  Future<TodoModel> updateTodo(TodoModel todo) async {
    final todos = await getAllTodos();
    final index = todos.indexWhere((t) => t.id == todo.id);
    if (index == -1) {
      throw Exception('Todo not found');
    }
    todos[index] = todo;
    await _saveTodos(todos);
    _todosStreamController.add(todos);
    return todo;
  }

  @override
  Future<void> deleteTodo(String id) async {
    final todos = await getAllTodos();
    todos.removeWhere((todo) => todo.id == id);
    await _saveTodos(todos);
    _todosStreamController.add(todos);
  }

  @override
  Stream<List<TodoModel>> watchAllTodos() {
    getAllTodos().then((todos) => _todosStreamController.add(todos));
    return _todosStreamController.stream;
  }

  Future<void> _saveTodos(List<TodoModel> todos) async {
    final todosJson = todos.map((todo) => todo.toJson()).toList();
    await sharedPreferences.setString(_todosKey, json.encode(todosJson));
  }

  void dispose() {
    _todosStreamController.close();
  }
}