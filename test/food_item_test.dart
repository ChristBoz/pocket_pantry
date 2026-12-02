import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/models/food_item.dart';

// Creates an item that expires [days] days from today
FoodItem itemIn(int days, {String name = 'Milk', String id = '1'}) {
  DateTime now = DateTime.now();
  DateTime today = DateTime(now.year, now.month, now.day);

  return FoodItem(
    id: id,
    name: name,
    expiryDate: today.add(Duration(days: days)),
    quantity: 1,
    unit: 'pcs',
  );
}

void main() {
  test('Soon threshold is 5 days (ID 202401398, last digit 8)', () {
    expect(FoodItem.soonThreshold, 5);
  });

  group('Status rule', () {
    test('-1 day left is Expired', () {
      expect(itemIn(-1).status, 'Expired');
    });

    test('0 days left (today) is Soon', () {
      expect(itemIn(0).status, 'Soon');
    });

    test('5 days left (threshold) is Soon', () {
      expect(itemIn(5).status, 'Soon');
    });

    test('6 days left (threshold + 1) is OK', () {
      expect(itemIn(6).status, 'OK');
    });
  });

  group('Days text', () {
    test('today, future and past', () {
      expect(itemIn(0).daysText, 'today');
      expect(itemIn(3).daysText, 'in 3 days');
      expect(itemIn(-2).daysText, '2 days ago');
    });
  });

  group('Sort rule: by name A-Z, same name -> fewest days left first', () {
    test('sorts by name A-Z, ignoring upper/lower case', () {
      List<FoodItem> items = [
        itemIn(1, name: 'Yogurt', id: '1'),
        itemIn(10, name: 'apples', id: '2'),
        itemIn(-1, name: 'Bread', id: '3'),
      ];

      items.sort(FoodItem.compare);

      expect(
        items.map((item) => item.name).toList(),
        ['apples', 'Bread', 'Yogurt'],
      );
    });

    test('tie-break: same name -> fewest days left first', () {
      List<FoodItem> items = [
        itemIn(8, name: 'Milk', id: 'late'),
        itemIn(-1, name: 'Milk', id: 'expired'),
        itemIn(2, name: 'Milk', id: 'soon'),
        itemIn(20, name: 'Eggs', id: 'eggs'),
      ];

      items.sort(FoodItem.compare);

      expect(
        items.map((item) => item.id).toList(),
        ['eggs', 'expired', 'soon', 'late'],
      );
    });
  });

  test('toJson / fromJson keeps all the fields', () {
    FoodItem item = FoodItem(
      id: '42',
      name: 'Rice',
      expiryDate: DateTime(2027, 1, 15),
      quantity: 2,
      unit: 'kg',
      barcode: '123',
    );

    FoodItem copy = FoodItem.fromJson(item.toJson());

    expect(copy.id, '42');
    expect(copy.name, 'Rice');
    expect(copy.expiryDate, DateTime(2027, 1, 15));
    expect(copy.quantity, 2);
    expect(copy.unit, 'kg');
    expect(copy.barcode, '123');
  });
}
