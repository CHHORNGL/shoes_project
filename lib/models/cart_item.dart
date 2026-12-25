import 'shoe.dart';

class CartItem {
  final Shoe shoe;
  final int size;
  int quantity;

  CartItem({required this.shoe, required this.size, this.quantity = 1});

  Map<String, dynamic> toJson() {
    return {'shoe': shoe.toJson(), 'size': size, 'quantity': quantity};
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final quantity = json['quantity'] as int? ?? 1;
    if (quantity < 1) throw const FormatException('Invalid bag quantity');
    return CartItem(
      shoe: Shoe.fromJson(json['shoe'] as Map<String, dynamic>),
      size: json['size'] as int,
      quantity: quantity,
    );
  }
}
