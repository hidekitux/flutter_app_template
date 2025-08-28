import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:{{package_name}}/features/todo/domain/entities/todo.dart';
import 'package:{{package_name}}/features/todo/presentation/widgets/todo_item_widget.dart';

void main() {
  group('TodoItemWidget', () {
    late Todo testTodo;
    late Todo completedTodo;
    late Todo overdueTodo;

    setUp(() {
      final now = DateTime.now();
      
      testTodo = Todo(
        id: '1',
        title: 'Test Todo',
        description: 'Test Description',
        isCompleted: false,
        createdAt: now,
        dueDate: now.add(const Duration(days: 7)),
        priority: TodoPriority.medium,
        tags: ['work', 'important'],
      );

      completedTodo = Todo(
        id: '2',
        title: 'Completed Todo',
        description: null,
        isCompleted: true,
        createdAt: now,
        completedAt: now,
        dueDate: null,
        priority: TodoPriority.low,
        tags: [],
      );

      overdueTodo = Todo(
        id: '3',
        title: 'Overdue Todo',
        description: 'This is overdue',
        isCompleted: false,
        createdAt: now,
        dueDate: now.subtract(const Duration(days: 1)),
        priority: TodoPriority.urgent,
        tags: ['urgent'],
      );
    });

    Widget createWidgetUnderTest(Todo todo) {
      return MaterialApp(
        home: Scaffold(
          body: TodoItemWidget(
            todo: todo,
            onToggle: () {},
            onDelete: () {},
            onTap: () {},
          ),
        ),
      );
    }

    testWidgets('should display todo title', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(testTodo));

      expect(find.text('Test Todo'), findsOneWidget);
    });

    testWidgets('should display todo description when present', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(testTodo));

      expect(find.text('Test Description'), findsOneWidget);
    });

    testWidgets('should not display description when null', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(completedTodo));

      expect(find.text('Test Description'), findsNothing);
    });

    testWidgets('should display checkbox with correct state', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(testTodo));

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, false);
    });

    testWidgets('should display checkbox as checked for completed todo', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(completedTodo));

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, true);
    });

    testWidgets('should display tags as chips', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(testTodo));

      expect(find.byType(Chip), findsNWidgets(2));
      expect(find.text('work'), findsOneWidget);
      expect(find.text('important'), findsOneWidget);
    });

    testWidgets('should display due date', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(testTodo));

      expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    });

    testWidgets('should display overdue indicator for overdue todos', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(overdueTodo));

      expect(find.text('Overdue'), findsOneWidget);
      
      // Check if calendar icon is red
      final iconFinder = find.byIcon(Icons.calendar_today);
      final icon = tester.widget<Icon>(iconFinder);
      expect(icon.color, Colors.red);
    });

    testWidgets('should display delete button', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(testTodo));

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('should trigger onToggle when checkbox is tapped', (tester) async {
      bool toggled = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoItemWidget(
              todo: testTodo,
              onToggle: () => toggled = true,
              onDelete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(Checkbox));
      expect(toggled, true);
    });

    testWidgets('should trigger onDelete when delete button is tapped', (tester) async {
      bool deleted = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoItemWidget(
              todo: testTodo,
              onToggle: () {},
              onDelete: () => deleted = true,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete_outline));
      expect(deleted, true);
    });

    testWidgets('should trigger onTap when item is tapped', (tester) async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoItemWidget(
              todo: testTodo,
              onToggle: () {},
              onDelete: () {},
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ListTile));
      expect(tapped, true);
    });

    testWidgets('should apply line-through style for completed todos', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(completedTodo));

      final titleText = tester.widget<Text>(find.text('Completed Todo'));
      expect(titleText.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('should display correct priority color', (tester) async {
      // Test urgent priority (red)
      await tester.pumpWidget(createWidgetUnderTest(overdueTodo));
      
      final container = tester.widget<Container>(
        find.byWidgetPredicate(
          (widget) => widget is Container && 
                      widget.decoration is BoxDecoration &&
                      (widget.decoration as BoxDecoration).color == Colors.red,
        ),
      );
      expect(container, isNotNull);
    });

    testWidgets('should display all priority levels correctly', (tester) async {
      final priorities = [
        (TodoPriority.low, Colors.green),
        (TodoPriority.medium, Colors.orange),
        (TodoPriority.high, Colors.deepOrange),
        (TodoPriority.urgent, Colors.red),
      ];

      for (final (priority, expectedColor) in priorities) {
        final todo = Todo(
          id: 'test',
          title: 'Priority Test',
          isCompleted: false,
          createdAt: DateTime.now(),
          priority: priority,
        );

        await tester.pumpWidget(createWidgetUnderTest(todo));
        
        final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
        expect(checkbox.activeColor, expectedColor);
        
        await tester.pumpAndSettle();
      }
    });
  });
}