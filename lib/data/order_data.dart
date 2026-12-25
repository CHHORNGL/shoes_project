import '../models/order_item.dart';
import '../state/app_store.dart';

List<OrderItem> get orders => AppStore.instance.orders;
