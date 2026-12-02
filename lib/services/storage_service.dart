import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';

class StorageService {
  static const String storageKey = 'pantry_items';

  static Future<void> saveItems(List<FoodItem> items) async {
    SharedPreferences prefs =
        await SharedPreferences.getInstance();

    String jsonString = jsonEncode(
      items.map((item) => item.toJson()).toList(),
    );

    await prefs.setString(storageKey, jsonString);
  }

  static Future<List<FoodItem>> loadItems() async {
    SharedPreferences prefs =
        await SharedPreferences.getInstance();

    String? jsonString = prefs.getString(storageKey);

    if (jsonString == null) {
      return [];
    }

    List<dynamic> jsonList = jsonDecode(jsonString);

    return jsonList.map((json) {
      return FoodItem.fromJson(json);
    }).toList();
  }
}