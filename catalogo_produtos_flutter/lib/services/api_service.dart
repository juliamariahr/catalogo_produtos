import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl =
      'http://10.0.2.2:3000'; // Android emulator localhost
  // Use 'http://localhost:3000' for web or iOS simulator
  // Use your computer's IP address for physical devices

  static const Duration timeout = Duration(seconds: 10);

  // Get all products from API
  Future<List<Product>> getProducts() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/produtos'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Product.fromJson(json)).toList();
      } else {
        throw ApiException(
          'Failed to load products: ${response.statusCode}',
          response.statusCode,
        );
      }
    } on SocketException {
      throw ApiException('No internet connection', 0);
    } on http.ClientException {
      throw ApiException('Client error occurred', 0);
    } catch (e) {
      throw ApiException('Unexpected error: $e', 0);
    }
  }

  // Create a new product
  Future<Product> createProduct(Product product) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/produtos'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(product.toJson()),
          )
          .timeout(timeout);

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return Product.fromJson(jsonData);
      } else {
        throw ApiException(
          'Failed to create product: ${response.statusCode}',
          response.statusCode,
        );
      }
    } on SocketException {
      throw ApiException('No internet connection', 0);
    } on http.ClientException {
      throw ApiException('Client error occurred', 0);
    } catch (e) {
      throw ApiException('Unexpected error: $e', 0);
    }
  }

  // Update an existing product
  Future<Product> updateProduct(Product product) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/produtos/${product.id}'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(product.toJson()),
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Product.fromJson(jsonData);
      } else {
        throw ApiException(
          'Failed to update product: ${response.statusCode}',
          response.statusCode,
        );
      }
    } on SocketException {
      throw ApiException('No internet connection', 0);
    } on http.ClientException {
      throw ApiException('Client error occurred', 0);
    } catch (e) {
      throw ApiException('Unexpected error: $e', 0);
    }
  }

  // Delete a product
  Future<void> deleteProduct(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/produtos/$id'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Failed to delete product: ${response.statusCode}',
          response.statusCode,
        );
      }
    } on SocketException {
      throw ApiException('No internet connection', 0);
    } on http.ClientException {
      throw ApiException('Client error occurred', 0);
    } catch (e) {
      throw ApiException('Unexpected error: $e', 0);
    }
  }

  // Check if API is available
  Future<bool> isApiAvailable() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/produtos'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

// Custom exception class for API errors
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() {
    return 'ApiException: $message (Status Code: $statusCode)';
  }
}
