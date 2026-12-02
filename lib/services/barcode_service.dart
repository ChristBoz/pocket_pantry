import 'dart:convert';
import 'package:http/http.dart' as http;

class BarcodeService {
  static Future<String?> lookupBarcode(String barcode) async {
    final url = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$barcode.json',
      {'fields': 'product_name'},
    );

    final response = await http.get(url).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode == 404) {
      return null;
    }

    if (response.statusCode != 200) {
      throw Exception('Request failed');
    }

    final data = jsonDecode(response.body);

    if (data['status'] == 0) {
      return null;
    }

    String? name = data['product']?['product_name'];

    if (name == null || name.trim().isEmpty) {
      return null;
    }

    return name.trim();
  }
}