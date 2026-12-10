import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthpal/wedgits/button_wedgit.dart';

void main() {
  testWidgets('ButtonWidget shows its text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ButtonWidget(btnText: 'Save')),
      ),
    );
    expect(find.text('Save'), findsOneWidget);
  });
}
