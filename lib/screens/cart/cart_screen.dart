import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/cart_item.dart';
import '../../models/collection.dart';
import '../../state/app_store.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final w = MediaQuery.sizeOf(context).width;
    final side = gutter(w);
    final items = Column(
      children: [
        for (final item in store.cartItems)
          _BagRow(key: ObjectKey(item), item: item),
      ],
    );
    final summary = Container(
      color: stone,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Bag summary',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 28),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              const Text('Subtotal'),
              Text(
                money(store.totalPrice()),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Flat-rate shipping: ${money(AppStore.flatRateShipping)}',
            style: const TextStyle(color: muted),
          ),
          const SizedBox(height: 22),
          StoreAction(
            'Review checkout',
            () => visit(context, '/checkout', arguments: '/bag'),
            icon: Icons.arrow_forward,
          ),
        ],
      ),
    );
    return StoreShell(
      body: ListView(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1370),
              child: Padding(
                padding: EdgeInsets.fromLTRB(side, 32, side, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PageIntro('Your selection', 'SHOPPING BAG.'),
                    const SizedBox(height: 24),
                    if (store.cartItems.isEmpty)
                      EmptyPanel(
                        'Your bag is empty.',
                        'Choose a pair and select your size to get started.',
                        'Shop footwear',
                        () => visit(context, '/shop'),
                      )
                    else if (w >= 820 &&
                        MediaQuery.textScalerOf(context).scale(16) < 24)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: items),
                          const SizedBox(width: 34),
                          Expanded(flex: 4, child: summary),
                        ],
                      )
                    else ...[
                      items,
                      const SizedBox(height: 20),
                      summary,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BagRow extends StatelessWidget {
  const _BagRow({super.key, required this.item});
  final CartItem item;
  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80,
              height: 88,
              child: ColoredBox(
                color: stone,
                child: ProductPhoto(item.shoe.image, flightTag: item),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => visit(
                      context,
                      productRoute(item.shoe),
                      arguments: item,
                    ),
                    child: Text(
                      item.shoe.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Text(
                    'Size ${item.size}   /   ${money(item.shoe.price)} each',
                    style: const TextStyle(color: muted),
                  ),
                  if (item.quantity > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        money(item.shoe.price * item.quantity),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Decrease quantity',
                        onPressed: item.quantity > 1
                            ? () => store.decreaseQuantity(item)
                            : null,
                        icon: const Icon(Icons.remove, size: 16),
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        tooltip: 'Increase quantity',
                        onPressed: () => store.increaseQuantity(item),
                        icon: const Icon(Icons.add, size: 16),
                      ),
                      IconButton(
                        tooltip: 'Remove ${item.shoe.name}',
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () async {
                          final remove = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text('Remove pair?'),
                              content: Text(
                                '${item.shoe.name}, size ${item.size}',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(c, false),
                                  child: const Text('Keep pair'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(c, true),
                                  child: const Text('Remove'),
                                ),
                              ],
                            ),
                          );
                          if (remove == true) store.removeFromCart(item);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 24),
      ],
    );
  }
}
