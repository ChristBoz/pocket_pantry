import 'dart:convert';
import 'package:http/http.dart' as http;

class BarcodeService {
  static const String notFoundMessage = 'Product not found';
  static const String noConnectionMessage = 'No connection, try again';

  // Build the Open Food Facts URL for a barcode
  static Uri buildUrl(String barcode) {
    return Uri.parse(
      'https://world.openfoodfacts.org/api/v2/product/'
      '$barcode.json?fields=product_name',
    );
  }

  // Look up a barcode.
  // Returns the product name if found.
  // Throws BarcodeNotFoundException if the product does not exist.
  // Throws any other exception if there is no connection.
  // The client can be replaced by a fake one in the tests.
  static Future<String> lookup(
    String barcode, {
    http.Client? client,
  }) async {
    http.Client httpClient = client ?? http.Client();

    http.Response response = await httpClient
        .get(buildUrl(barcode.trim()))
        .timeout(const Duration(seconds: 10));

    // Open Food Facts answers 404 with {"status":0} for unknown barcodes
    if (response.statusCode == 404) {
      throw BarcodeNotFoundException();
    }

    if (response.statusCode != 200) {
      throw Exception('Request failed: ${response.statusCode}');
    }

    Map<String, dynamic> json = jsonDecode(response.body);
    dynamic product = json['product'];

    String? name;
    if (product is Map) {
      name = product['product_name'];
    }

    if (json['status'] == 0 || name == null || name.trim().isEmpty) {
      throw BarcodeNotFoundException();
    }

    return name.trim();
  }
}

class BarcodeNotFoundException implements Exception {}
