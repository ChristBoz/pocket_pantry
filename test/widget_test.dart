import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('empty pantry, then Save on an empty form shows errors',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const PocketPantryApp());
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Item'));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Select an expiry date'), findsOneWidget);
    expect(find.text('Enter a positive whole number'), findsOneWidget);
  });

  testWidgets('saved items are loaded and sorted by name',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'pantry_items': '['
          '{"id":"1","name":"Milk","expiryDate":"2099-01-01T00:00:00.000",'
          '"quantity":1,"unit":"L","barcode":null},'
          '{"id":"2","name":"Apples","expiryDate":"2099-01-01T00:00:00.000",'
          '"quantity":2,"unit":"kg","barcode":null}'
          ']',
    });

    await tester.pumpWidget(const PocketPantryApp());
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (2)'), findsOneWidget);
    expect(find.text('2 kg'), findsOneWidget);

    double applesY = tester.getTopLeft(find.text('Apples')).dy;
    double milkY = tester.getTopLeft(find.text('Milk')).dy;
    expect(applesY < milkY, isTrue);
  });
}
