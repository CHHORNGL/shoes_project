import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/shoe.dart';

class ShoeApiService {
  ShoeApiService({String? baseUrl})
    : baseUrl = (baseUrl ?? defaultBaseUrl).replaceFirst(RegExp(r'/+$'), '');

  static String get defaultBaseUrl =>
      const bool.hasEnvironment('SHOE_API_URL')
      ? const String.fromEnvironment('SHOE_API_URL')
      : !kIsWeb && kDebugMode && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:3000'
      : '';

  final String baseUrl;

  Future<List<Shoe>> fetchShoes() async {
    final response = await http
        .get(Uri.parse('$baseUrl/shoes'))
        .timeout(const Duration(seconds: 3));

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch shoes');
    }

    final List<dynamic> data = _readShoesList(jsonDecode(response.body));
    return data.map((item) => _readShoe(item as Map<String, dynamic>)).toList();
  }

  Future<Shoe> addShoe(Shoe shoe) async {
    if (baseUrl.isEmpty) throw StateError('Catalog API is not configured');
    final response = await http
        .post(
          Uri.parse('$baseUrl/shoes'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': shoe.name,
            'image': shoe.image,
            'price': shoe.price,
            'sizes': shoe.sizes.join(','),
            if (shoe.category != null) 'category': shoe.category,
          }),
        )
        .timeout(const Duration(seconds: 3));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add shoe');
    }

    return _readShoe(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Shoe _readShoe(Map<String, dynamic> json) {
    final shoe = Shoe.fromJson(json);
    if (shoe.image.startsWith('assets/') || Uri.parse(shoe.image).isAbsolute) {
      return shoe;
    }
    return Shoe(
      name: shoe.name,
      price: shoe.price,
      sizes: shoe.sizes,
      category: shoe.category,
      image: Uri.parse('$baseUrl/').resolve(shoe.image).toString(),
    );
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
