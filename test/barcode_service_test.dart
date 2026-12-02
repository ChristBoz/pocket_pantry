import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_pantry/services/barcode_service.dart';

void main() {
  test('builds the Open Food Facts URL', () {
    expect(
      BarcodeService.buildUrl('3017624010701').toString(),
      'https://world.openfoodfacts.org/api/v2/product/'
      '3017624010701.json?fields=product_name',
    );
  });

  test('found: returns product_name', () async {
    MockClient client = MockClient((request) async {
      return http.Response(
        '{"status":1,"product":{"product_name":"Nutella"}}',
        200,
      );
    });

    String name = await BarcodeService.lookup(
      '3017624010701',
      client: client,
    );

    expect(name, 'Nutella');
  });

  test('status 0: product not found', () async {
    MockClient client = MockClient((request) async {
      return http.Response('{"status":0}', 404);
    });

    expect(
      BarcodeService.lookup('1', client: client),
      throwsA(isA<BarcodeNotFoundException>()),
    );
  });

  test('no product name: product not found', () async {
    MockClient client = MockClient((request) async {
      return http.Response('{"status":1,"product":{}}', 200);
    });

    expect(
      BarcodeService.lookup('1', client: client),
      throwsA(isA<BarcodeNotFoundException>()),
    );
  });

  test('no internet: throws a different error', () async {
    MockClient client = MockClient((request) async {
      throw const SocketException('No internet');
    });

    expect(
      BarcodeService.lookup('1', client: client),
      throwsA(isA<SocketException>()),
    );
  });
}
