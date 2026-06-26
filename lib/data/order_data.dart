import '../models/order_item.dart';
import '../state/app_store.dart';

List<OrderItem> get orders => AppStore.instance.orders;

void placeCurrentCartOrder({required double totalPrice}) {
  AppStore.instance.placeCurrentCartOrder(totalPrice: totalPrice);
}
