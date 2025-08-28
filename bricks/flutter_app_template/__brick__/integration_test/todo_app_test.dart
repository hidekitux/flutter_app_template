import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:{{package_name}}/app.dart';
import 'package:{{package_name}}/core/di/app_providers.dart';
import 'package:{{package_name}}/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Todo App Integration Tests', () {
    setUp(() async {
      // Clear shared preferences before each test
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    });

    testWidgets('should create, complete, and delete a todo', (tester) async {
      // Initialize the app
      await app.main();
      await tester.pumpAndSettle();

      // Navigate to Todo screen if not already there
      final todoNavButton = find.text('Go to Todo List');
      if (todoNavButton.evaluate().isNotEmpty) {
        await tester.tap(todoNavButton);
        await tester.pumpAndSettle();
      }

      // Check initial empty state
      expect(find.text('No todos yet'), findsOneWidget);

      // Tap the FAB to add a new todo
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Fill in the todo form
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && 
                      widget.decoration?.labelText == 'Title',
        ),
        'Integration Test Todo',
      );
      
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && 
                      widget.decoration?.labelText == 'Description (optional)',
        ),
        'This todo was created in an integration test',
      );

      // Select high priority
      await tester.tap(find.text('Medium').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('High').last);
      await tester.pumpAndSettle();

      // Add tags
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && 
                      widget.decoration?.labelText == 'Tags (comma separated)',
        ),
        'test, integration',
      );

      // Save the todo
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Verify the todo appears in the list
      expect(find.text('Integration Test Todo'), findsOneWidget);
      expect(find.text('This todo was created in an integration test'), findsOneWidget);

      // Toggle the todo as completed
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      // Verify the todo is marked as completed (strikethrough text)
      final todoText = tester.widget<Text>(find.text('Integration Test Todo'));
      expect(todoText.style?.decoration, TextDecoration.lineThrough);

      // Filter to show only active todos
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Active'));
      await tester.pumpAndSettle();

      // Verify completed todo is not shown
      expect(find.text('No active todos'), findsOneWidget);

      // Switch back to all todos
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();

      // Delete the todo
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Confirm deletion
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      // Verify the todo is deleted
      expect(find.text('No todos yet'), findsOneWidget);
      expect(find.text('Integration Test Todo'), findsNothing);
    });

    testWidgets('should edit an existing todo', (tester) async {
      await app.main();
      await tester.pumpAndSettle();

      // Navigate to Todo screen
      final todoNavButton = find.text('Go to Todo List');
      if (todoNavButton.evaluate().isNotEmpty) {
        await tester.tap(todoNavButton);
        await tester.pumpAndSettle();
      }

      // Create a todo
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && 
                      widget.decoration?.labelText == 'Title',
        ),
        'Original Title',
      );

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Tap on the todo to edit it
      await tester.tap(find.text('Original Title'));
      await tester.pumpAndSettle();

      // Clear and enter new title
      final titleField = find.byWidgetPredicate(
        (widget) => widget is TextField && 
                    widget.decoration?.labelText == 'Title',
      );
      await tester.enterText(titleField, '');
      await tester.enterText(titleField, 'Updated Title');

      // Add a description
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && 
                      widget.decoration?.labelText == 'Description (optional)',
        ),
        'Added description',
      );

      // Update the todo
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      // Verify the changes
      expect(find.text('Updated Title'), findsOneWidget);
      expect(find.text('Added description'), findsOneWidget);
      expect(find.text('Original Title'), findsNothing);
    });

    testWidgets('should filter todos correctly', (tester) async {
      await app.main();
      await tester.pumpAndSettle();

      // Navigate to Todo screen
      final todoNavButton = find.text('Go to Todo List');
      if (todoNavButton.evaluate().isNotEmpty) {
        await tester.tap(todoNavButton);
        await tester.pumpAndSettle();
      }

      // Create multiple todos with different states
      // Todo 1: Active
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && 
                      widget.decoration?.labelText == 'Title',
        ),
        'Active Todo',
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Todo 2: Will be completed
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && 
                      widget.decoration?.labelText == 'Title',
        ),
        'Completed Todo',
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Complete the second todo
      await tester.tap(find.byType(Checkbox).last);
      await tester.pumpAndSettle();

      // Test filter: All (should show 2)
      expect(find.text('Active Todo'), findsOneWidget);
      expect(find.text('Completed Todo'), findsOneWidget);

      // Test filter: Active
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Active'));
      await tester.pumpAndSettle();

      expect(find.text('Active Todo'), findsOneWidget);
      expect(find.text('Completed Todo'), findsNothing);

      // Test filter: Completed
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();

      expect(find.text('Active Todo'), findsNothing);
      expect(find.text('Completed Todo'), findsOneWidget);
    });

    testWidgets('should handle due dates correctly', (tester) async {
      await app.main();
      await tester.pumpAndSettle();

      // Navigate to Todo screen
      final todoNavButton = find.text('Go to Todo List');
      if (todoNavButton.evaluate().isNotEmpty) {
        await tester.tap(todoNavButton);
        await tester.pumpAndSettle();
      }

      // Create a todo with due date
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && 
                      widget.decoration?.labelText == 'Title',
        ),
        'Todo with Due Date',
      );

      // Set due date
      await tester.tap(find.text('No due date'));
      await tester.pumpAndSettle();

      // Select a date (OK button in date picker)
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Save the todo
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Verify the todo shows a calendar icon (indicating it has a due date)
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    });
  });
}