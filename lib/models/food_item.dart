class FoodItem {
  String id;
  String name;
  DateTime expiryDate;
  int quantity;
  String unit;
  String? barcode;

  static const int soonThreshold = 5;

  FoodItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.quantity,
    required this.unit,
    this.barcode,
  });

  int get daysLeft {
    DateTime now = DateTime.now();

    DateTime today = DateTime.utc(
      now.year,
      now.month,
      now.day,
    );

    DateTime expiry = DateTime.utc(
      expiryDate.year,
      expiryDate.month,
      expiryDate.day,
    );

    return expiry.difference(today).inDays;
  }

  String get status {
    if (daysLeft < 0) {
      return 'Expired';
    } else if (daysLeft <= soonThreshold) {
      return 'Soon';
    } else {
      return 'OK';
    }
  }

  String get daysText {
    int days = daysLeft;

    if (days == 0) {
      return 'today';
    } else if (days == 1) {
      return 'in 1 day';
    } else if (days == -1) {
      return '1 day ago';
    } else if (days < 0) {
      return '${-days} days ago';
    } else {
      return 'in $days days';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'expiryDate': expiryDate.toIso8601String(),
      'quantity': quantity,
      'unit': unit,
      'barcode': barcode,
    };
  }

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      name: json['name'],
      expiryDate: DateTime.parse(json['expiryDate']),
      quantity: json['quantity'],
      unit: json['unit'],
      barcode: json['barcode'],
    );
  }

  static int compare(FoodItem a, FoodItem b) {
    int result = a.name.toLowerCase().compareTo(
      b.name.toLowerCase(),
    );

    if (result == 0) {
      return a.daysLeft.compareTo(b.daysLeft);
    }

    return result;
  }
}