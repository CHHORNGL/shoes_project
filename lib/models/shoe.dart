class Shoe {
  final String name;
  final String image;
  final double price;
  final List<int> sizes;
  final String? category;

  Shoe({
    required this.name,
    required this.image,
    required this.price,
    required this.sizes,
    this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'image': image,
      'price': price,
      'sizes': sizes,
      if (category != null) 'category': category,
    };
  }

  factory Shoe.fromJson(Map<String, dynamic> json) {
    return Shoe(
      name: _readString(json, const ['name', 'shoe_name', 'title']),
      image: _readString(json, const ['image', 'image_url', 'imageUrl']),
      price: _readDouble(json, const ['price', 'shoe_price']),
      sizes: _readSizes(json['sizes'] ?? json['shoe_sizes']),
      category: switch (json['category']) {
        final String value when value.trim().isNotEmpty => value.trim(),
        _ => null,
      },
    );
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    throw FormatException('Missing required field: ${keys.first}');
  }

  static double _readDouble(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    throw FormatException('Missing required numeric field: ${keys.first}');
  }

  static List<int> _readSizes(dynamic value) {
    if (value is List) {
      return value.map((size) => int.parse(size.toString())).toList();
    }

    if (value is String) {
      return value
          .split(',')
          .map((size) => int.tryParse(size.trim()))
          .whereType<int>()
          .toList();
    }

    return const [];
  }
}
