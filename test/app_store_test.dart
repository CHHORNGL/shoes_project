import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:shoes_project/data/shoe_data.dart';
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

  test('persisted legacy orders and notifications survive bag edits', () async {
    final item = {'shoe': shoes.first.toJson(), 'size': 40, 'quantity': 1};
    await store.resetForTesting(
      mockValues: {
        'orders': jsonEncode([
          {
            'id': 'legacy',
            'items': [item],
            'total': 220.89,
            'date': '2025-05-06',
            'status': 'confirmed',
          },
        ]),
        'notifications_today': jsonEncode([
          {
            'id': 'receipt',
            'title': 'Order confirmed',
            'subtitle': 'Prior order',
            'image': shoes.first.image,
            'type': 'orderUpdate',
          },
        ]),
      },
    );
    store.addToCart(shoes.first, 40);
    store.markNotificationAsRead(store.notificationsToday.single);
    await _settleStore();
    await store.load();
    expect(store.orders.single.id, 'legacy');
    expect(store.orders.single.items.single.size, 40);
    expect(store.notificationsToday.single.isRead, isTrue);
    expect(store.cartItems.single.quantity, 1);
  });
}
