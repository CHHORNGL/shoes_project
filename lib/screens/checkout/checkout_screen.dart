import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    const shipping = 20.90;
    return StoreShell(
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageIntro('Order review', 'CHECKOUT.'),
                  const SizedBox(height: 28),
                  if (store.cartItems.isEmpty)
                    EmptyPanel(
                      'Your bag is empty.',
                      'Add a pair before reviewing checkout.',
                      'Shop footwear',
                      () => visit(context, '/shop'),
                    )
                  else ...[
                    for (final item in store.cartItems)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.shoe.name),
                        subtitle: Text(
                          'Size ${item.size}   /   Qty ${item.quantity}',
                        ),
                        trailing: Text(money(item.quantity * item.shoe.price)),
                      ),
                    const Divider(),
                    Semantics(
                      container: true,
                      label:
                          'Order totals. Subtotal ${money(store.totalPrice())}. '
                          'Shipping ${money(shipping)}. '
                          'Order total ${money(store.totalPrice() + shipping)}.',
                      child: Column(
                        children: [
                          _row('Subtotal', store.totalPrice()),
                          _row('Shipping', shipping),
                          const Divider(),
                          _row('Order total', store.totalPrice() + shipping),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      color: stone,
                      padding: const EdgeInsets.all(20),
                      child: Semantics(
                        container: true,
                        liveRegion: true,
                        label:
                            'Online payment unavailable. Your bag is saved on this device. '
                            'Online orders will open when the store connects a payment provider.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Online payment unavailable',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Your bag is saved on this device. Online orders will open when the store connects a payment provider.',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    StoreAction(
                      'Return to bag',
                      () => visit(context, '/bag'),
                      icon: Icons.shopping_bag_outlined,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String name, double amount) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(name),
        Text(
          money(amount),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}
