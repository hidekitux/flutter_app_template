import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';

part 'todo_model.freezed.dart';
part 'todo_model.g.dart';

@freezed
class TodoModel with _$TodoModel {
  const factory TodoModel({
    required String id,
    required String title,
    String? description,
    required bool isCompleted,
    required DateTime createdAt,
    DateTime? completedAt,
    DateTime? dueDate,
    required TodoPriority priority,
    required List<String> tags,
  }) = _TodoModel;

  const TodoModel._();

  factory TodoModel.fromJson(Map<String, dynamic> json) =>
      _$TodoModelFromJson(json);

  factory TodoModel.fromEntity(Todo todo) => TodoModel(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        isCompleted: todo.isCompleted,
        createdAt: todo.createdAt,
        completedAt: todo.completedAt,
        dueDate: todo.dueDate,
        priority: todo.priority,
        tags: todo.tags,
      );

  Todo toEntity() => Todo(
        id: id,
        title: title,
        description: description,
        isCompleted: isCompleted,
        createdAt: createdAt,
        completedAt: completedAt,
        dueDate: dueDate,
        priority: priority,
        tags: tags,
      );
}