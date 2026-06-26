import 'cart_item.dart';

enum OrderStatus { pending, confirmed, delivered, cancelled }

class OrderItem {
  final String id;
  final List<CartItem> items;
  final double total;
  final DateTime date;
  final OrderStatus status;

  OrderItem({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
    this.status = OrderStatus.confirmed,
  });

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'total': total,
      'date': date.toIso8601String(),
      'status': status.name,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final String? rawStatus = json['status'] as String?;

    return OrderItem(
      id: (json['id'] as String?) ?? '',
      items: (json['items'] as List<dynamic>)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      status: OrderStatus.values.firstWhere(
        (value) => value.name == rawStatus,
        orElse: () => OrderStatus.confirmed,
      ),
    );
  }
}
