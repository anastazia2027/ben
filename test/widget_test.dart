import 'package:benk_app/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('adds a task and marks it complete', (tester) async {
    await tester.pumpWidget(const MahamiApp());
    await tester.pumpAndSettle();

    expect(find.text('لا توجد مهام بعد'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-task-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-task-input')),
      'قراءة كتاب',
    );
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(find.text('قراءة كتاب'), findsOneWidget);
    expect(find.text('1 متبقية'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('رائع! أنجزت كل مهامك.'), findsOneWidget);
    expect(find.text('0 متبقية'), findsOneWidget);
  });

  testWidgets('restores saved tasks after reopening the app', (tester) async {
    await tester.pumpWidget(const MahamiApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-task-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-task-input')),
      'مراجعة الدرس',
    );
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MahamiApp());
    await tester.pumpAndSettle();

    expect(find.text('مراجعة الدرس'), findsOneWidget);
  });
}
