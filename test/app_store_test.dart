import 'package:flutter_test/flutter_test.dart';

import 'package:shoes_project/data/shoe_data.dart';
import 'package:shoes_project/models/order_item.dart';
import 'package:shoes_project/state/app_store.dart';

Future<void> _settleStore() async {
  await Future<void>.delayed(const Duration(milliseconds: 10));
}

void main() {
  final store = AppStore.instance;

  setUp(() async {
    await store.resetForTesting(mockValues: {});
  });

  test('cart operations update quantity and total', () async {
    store.addToCart(shoes.first, shoes.first.sizes.first);
    store.addToCart(shoes.first, shoes.first.sizes.first);
    await _settleStore();

    expect(store.cartItems.length, 1);
    expect(store.cartItems.first.quantity, 2);
    expect(store.totalPrice(), closeTo(shoes.first.price * 2, 0.001));

    store.decreaseQuantity(store.cartItems.first);
    await _settleStore();

    expect(store.cartItems.first.quantity, 1);
  });

  test('checkout creates confirmed order and notification', () async {
    store.addToCart(shoes.first, shoes.first.sizes.first);
    await _settleStore();

    final OrderItem? order = store.placeCurrentCartOrder(totalPrice: store.totalPrice() + 20.90);
    await _settleStore();

    expect(order, isNotNull);
    expect(order!.id, startsWith('ORD-'));
    expect(order.status, OrderStatus.confirmed);
    expect(store.cartItems, isEmpty);
    expect(store.orders.first.id, order.id);
    expect(store.notificationsToday.first.type.name, 'orderUpdate');
  });

  test('store reload keeps persisted orders and notifications', () async {
    store.addToCart(shoes[1], shoes[1].sizes.first);
    await _settleStore();
    final order = store.placeCurrentCartOrder(totalPrice: store.totalPrice() + 20.90);
    await _settleStore();

    await store.load();

    expect(store.orders, isNotEmpty);
    expect(store.orders.first.id, order!.id);
    expect(store.notificationsToday.any((item) => item.id == 'notif-${order.id}'), isTrue);
  });
}
