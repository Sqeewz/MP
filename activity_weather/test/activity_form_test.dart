import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:activity_weather/screens/activity_form_page.dart';

void main() {
  testWidgets('shows error when title is blank and save is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ActivityFormPage()),
    );

    await tester.tap(find.text('บันทึก'));
    await tester.pump();

    expect(
      find.text('ต้องใส่ชื่อหรือใส่เกิน 60 ตัวอักษร'),
      findsOneWidget,
    );
  });

  testWidgets('shows category error when title is valid but category is empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ActivityFormPage()),
    );

    await tester.enterText(find.byType(TextFormField).first, 'เดินเล่น');
    await tester.tap(find.text('บันทึก'));
    await tester.pump();

    expect(find.text('ต้องใส่ชื่อหรือใส่เกิน 60 ตัวอักษร'), findsNothing);
    expect(find.text('กรุณาเลือกหมวดหมู่'), findsOneWidget);
  });
}

