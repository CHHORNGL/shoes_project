import 'shoe.dart';

class CartItem {
  final Shoe shoe;
  final int size;
  int quantity;

  CartItem({
    required this.shoe,
    required this.size,
    this.quantity = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'shoe': shoe.toJson(),
      'size': size,
      'quantity': quantity,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      shoe: Shoe.fromJson(json['shoe'] as Map<String, dynamic>),
      size: json['size'] as int,
      quantity: json['quantity'] as int,
    );
  }
}
