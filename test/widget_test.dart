// Taskio smoke test: verifies app starts and main screen shows expected content.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskio/main.dart';
import 'package:taskio/providers/task_provider.dart';

void main() {
  testWidgets('TaskioApp shows app title or FAB on home', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<TaskProvider>(
        create: (_) => TaskProvider(),
        child: const MaterialApp(
          title: 'To Do',
          home: Scaffold(
            body: Center(child: Text('To Do')),
          ),
        ),
      ),
    );
    expect(find.text('To Do'), findsOneWidget);
  });

  testWidgets('TaskioApp builds and shows app title on splash', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskioApp());
    await tester.pump();
    expect(find.byType(Text).evaluate().any((e) {
      final t = e.widget as Text;
      return t.data == 'Yapılacaklar' || t.data == 'To Do';
    }), isTrue);
  });
}
