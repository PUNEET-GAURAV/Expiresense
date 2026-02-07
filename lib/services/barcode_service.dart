import 'dart:convert';
import 'package:http/http.dart' as http;

class BarcodeService {
  static const String _baseUrl = 'https://world.openfoodfacts.org/api/v2/product/';

  /// Fetches product information from Open Food Facts API using the barcode.
  static Future<Map<String, String>?> fetchProductInfo(String barcode) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl$barcode.json'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 1) {
          final product = data['product'];
          String name = product['product_name'] ?? 'Unknown Product';
          if (product['brands'] != null && product['brands'].toString().isNotEmpty) {
            name = '${product['brands']} - $name';
          }
          if (product['quantity'] != null && product['quantity'].toString().isNotEmpty) {
            name = '$name (${product['quantity']})';
          }
          return {
            'name': name,
            'image': product['image_front_url'] ?? '',
            'barcode': barcode,
          };
        }
      }
      return null;
    } catch (e) {
      print('Error fetching product info: $e');
      return null;
    }
  }
}
