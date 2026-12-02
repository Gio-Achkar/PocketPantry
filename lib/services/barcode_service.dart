import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// The three possible answers of a barcode lookup.
sealed class LookupResult {}

/// The product exists and has a name.
class ProductFound extends LookupResult {
  ProductFound(this.name);
  final String name;
}

/// The server answered, but the product is unknown (status 0) or has no name.
class ProductNotFound extends LookupResult {}

/// No internet, timeout, server error or unreadable answer.
class LookupFailed extends LookupResult {}

/// Looks up a product name on the Open Food Facts web service.
class BarcodeService {
  /// [client] can be replaced by a fake client in tests.
  BarcodeService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Closes the HTTP connection. Called when the form screen is closed.
  void dispose() => _client.close();

  Future<LookupResult> lookUp(String barcode) async {
    // https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name
    final url = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$barcode.json',
      {'fields': 'product_name'},
    );

    try {
      final response = await _client.get(
        url,
        // Open Food Facts asks apps to identify themselves.
        headers: {'User-Agent': 'PocketPantry/1.0 (student project)'},
      ).timeout(const Duration(seconds: 10));

      // An unknown barcode comes back as 404 with {"status": 0}.
      if (response.statusCode != 200 && response.statusCode != 404) {
        return LookupFailed();
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final product = json['product'];
      final name = product is Map ? product['product_name'] : null;

      if (json['status'] == 0 || name is! String || name.trim().isEmpty) {
        return ProductNotFound();
      }
      return ProductFound(name.trim());
    } catch (_) {
      // SocketException (no internet), TimeoutException, bad JSON, ...
      return LookupFailed();
    }
  }
}
