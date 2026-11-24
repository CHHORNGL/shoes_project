import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/shoe.dart';

class ShoeApiService {
  ShoeApiService({String? baseUrl}) : baseUrl = baseUrl ?? defaultBaseUrl;

  static const String defaultBaseUrl = 'http://10.0.2.2:3000';

  final String baseUrl;

  Future<List<Shoe>> fetchShoes() async {
    final response = await http
        .get(Uri.parse('$baseUrl/shoes'))
        .timeout(const Duration(seconds: 3));

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch shoes');
    }

    final List<dynamic> data = _readShoesList(jsonDecode(response.body));
    return data
        .map((item) => Shoe.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Shoe> addShoe(Shoe shoe) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/shoes'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': shoe.name,
            'image': shoe.image,
            'price': shoe.price,
            'sizes': shoe.sizes.join(','),
          }),
        )
        .timeout(const Duration(seconds: 3));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add shoe');
    }

    return Shoe.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  List<dynamic> _readShoesList(dynamic body) {
    if (body is List) return body;

    if (body is Map<String, dynamic>) {
      final value = body['shoes'] ?? body['data'] ?? body['results'];
      if (value is List) return value;
    }

    throw const FormatException('API response must be a shoe list');
  }
}
