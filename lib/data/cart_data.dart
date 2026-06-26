import '../models/cart_item.dart';
import '../models/shoe.dart';
import '../state/app_store.dart';

List<CartItem> get cartItems => AppStore.instance.cartItems;

void addToCart(Shoe shoe, int size) {
  AppStore.instance.addToCart(shoe, size);
}

void increaseQuantity(CartItem item) {
  AppStore.instance.increaseQuantity(item);
}

void decreaseQuantity(CartItem item) {
  AppStore.instance.decreaseQuantity(item);
}

void removeFromCart(CartItem item) {
  AppStore.instance.removeFromCart(item);
}

double totalPrice() {
  return AppStore.instance.totalPrice();
}
