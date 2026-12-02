import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_pantry/services/barcode_service.dart';

void main() {
  // Builds a service whose web requests are answered by [handler]
  // instead of the real internet.
  BarcodeService serviceAnswering(Future<http.Response> Function(http.Request) handler) =>
      BarcodeService(client: MockClient(handler));

  test('calls the right URL and returns the product name', () async {
    late Uri calledUrl;
    final service = serviceAnswering((request) async {
      calledUrl = request.url;
      return http.Response(
        '{"code":"3017624010701","product":{"product_name":"Nutella"},"status":1}',
        200,
      );
    });

    final result = await service.lookUp('3017624010701');

    expect(calledUrl.toString(),
        'https://world.openfoodfacts.org/api/v2/product/3017624010701.json?fields=product_name');
    expect(result, isA<ProductFound>());
    expect((result as ProductFound).name, 'Nutella');
  });

  test('status 0 means Product not found', () async {
    final service = serviceAnswering((_) async => http.Response(
        '{"code":"123","status":0,"status_verbose":"product not found"}', 404));

    expect(await service.lookUp('123'), isA<ProductNotFound>());
  });

  test('a product without a name means Product not found', () async {
    final service = serviceAnswering((_) async =>
        http.Response('{"code":"123","product":{"product_name":""},"status":1}', 200));

    expect(await service.lookUp('123'), isA<ProductNotFound>());
  });

  test('no internet means No connection', () async {
    final service = serviceAnswering((_) async => throw const SocketException('offline'));

    expect(await service.lookUp('3017624010701'), isA<LookupFailed>());
  });

  test('a server error means No connection', () async {
    final service = serviceAnswering((_) async => http.Response('oops', 500));

    expect(await service.lookUp('3017624010701'), isA<LookupFailed>());
  });
}
