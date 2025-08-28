import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{package_name}}/core/localization/locale_extensions.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/presentation/providers/todo_providers.dart';
import 'package:{{package_name}}/features/todo/presentation/widgets/todo_item_widget.dart';
import 'package:{{package_name}}/features/todo/presentation/widgets/add_todo_dialog.dart';

class TodoListScreen extends ConsumerStatefulWidget {
  const TodoListScreen({super.key});

  @override
  ConsumerState<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends ConsumerState<TodoListScreen> {
  TodoFilter _currentFilter = TodoFilter.all;

  @override
  Widget build(BuildContext context) {
    final todosStream = ref.watch(todosStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.todosTitle),
        actions: [
          PopupMenuButton<TodoFilter>(
            icon: const Icon(Icons.filter_list),
            onSelected: (filter) {
              setState(() {
                _currentFilter = filter;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: TodoFilter.all,
                child: Text('All'),
              ),
              const PopupMenuItem(
                value: TodoFilter.active,
                child: Text('Active'),
              ),
              const PopupMenuItem(
                value: TodoFilter.completed,
                child: Text('Completed'),
              ),
              const PopupMenuItem(
                value: TodoFilter.today,
                child: Text('Today'),
              ),
              const PopupMenuItem(
                value: TodoFilter.overdue,
                child: Text('Overdue'),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            padding: const EdgeInsets.all(8),
            child: Text(
              _getFilterTitle(_currentFilter),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      ),
      body: todosStream.when(
        data: (todos) {
          final filteredTodos = _filterTodos(todos, _currentFilter);
          
          if (filteredTodos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getEmptyMessage(_currentFilter),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredTodos.length,
            itemBuilder: (context, index) {
              final todo = filteredTodos[index];
              return TodoItemWidget(
                key: ValueKey(todo.id),
                todo: todo,
                onToggle: () => _toggleTodo(todo.id),
                onDelete: () => _deleteTodo(todo.id),
                onTap: () => _editTodo(todo),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(todosStreamProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  List<Todo> _filterTodos(List<Todo> todos, TodoFilter filter) {
    switch (filter) {
      case TodoFilter.all:
        return todos;
      case TodoFilter.active:
        return todos.where((todo) => !todo.isCompleted).toList();
      case TodoFilter.completed:
        return todos.where((todo) => todo.isCompleted).toList();
      case TodoFilter.today:
        return todos.where((todo) => todo.isDueToday).toList();
      case TodoFilter.overdue:
        return todos.where((todo) => todo.isOverdue).toList();
    }
  }

  String _getFilterTitle(TodoFilter filter) {
    switch (filter) {
      case TodoFilter.all:
        return 'All Todos';
      case TodoFilter.active:
        return 'Active Todos';
      case TodoFilter.completed:
        return 'Completed Todos';
      case TodoFilter.today:
        return 'Today\'s Todos';
      case TodoFilter.overdue:
        return 'Overdue Todos';
    }
  }

  String _getEmptyMessage(TodoFilter filter) {
    switch (filter) {
      case TodoFilter.all:
        return 'No todos yet';
      case TodoFilter.active:
        return 'No active todos';
      case TodoFilter.completed:
        return 'No completed todos';
      case TodoFilter.today:
        return 'No todos for today';
      case TodoFilter.overdue:
        return 'No overdue todos';
    }
  }

  Future<void> _showAddTodoDialog() async {
    await showDialog(
      context: context,
      builder: (context) => const AddTodoDialog(),
    );
  }

  Future<void> _toggleTodo(String todoId) async {
    final toggleTodoComplete = ref.read(toggleTodoCompleteProvider);
    await toggleTodoComplete(todoId);
  }

  Future<void> _deleteTodo(String todoId) async {
    final deleteTodo = ref.read(deleteTodoProvider);
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Todo'),
        content: const Text('Are you sure you want to delete this todo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await deleteTodo(todoId);
    }
  }

  Future<void> _editTodo(Todo todo) async {
    await showDialog(
      context: context,
      builder: (context) => AddTodoDialog(todo: todo),
    );
  }
}