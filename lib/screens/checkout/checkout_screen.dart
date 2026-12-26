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
    final width = MediaQuery.sizeOf(context).width;
    const shipping = AppStore.flatRateShipping;
    final subtotal = store.totalPrice();
    final items = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your pairs',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        for (final item in store.cartItems) ...[
          const Divider(height: 24),
          Row(
            children: [
              SizedBox(
                width: 72,
                height: 64,
                child: ColoredBox(
                  color: stone,
                  child: ProductPhoto(item.shoe.image),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.shoe.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Size ${item.size}   /   Qty ${item.quantity}',
                      style: const TextStyle(color: muted),
                    ),
                    Text(money(item.quantity * item.shoe.price)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
    final summary = Container(
      color: ink,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Order summary', style: display(32, color: canvas)),
          const SizedBox(height: 16),
          _total('Subtotal', subtotal),
          _total('Flat-rate shipping', shipping),
          const Divider(color: Color(0xff555a52), height: 24),
          _total('Order total', subtotal + shipping, emphasis: true),
          const SizedBox(height: 24),
          const Text(
            'Online payment unavailable',
            style: TextStyle(
              color: canvas,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your bag stays saved on this device until you are ready to return.',
            style: TextStyle(color: Color(0xffd6d9cd), height: 1.45),
          ),
          const SizedBox(height: 20),
          StoreAction(
            'Return to bag',
            () {
              if (ModalRoute.settingsOf(context)?.arguments == '/bag' &&
                  Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                visit(context, '/bag');
              }
            },
            light: true,
            icon: Icons.shopping_bag_outlined,
          ),
        ],
      ),
    );
    return StoreShell(
      body: ListView(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1300),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter(width),
                  32,
                  gutter(width),
                  40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const PageIntro('Order review', 'CHECKOUT.'),
                    const SizedBox(height: 26),
                    if (store.cartItems.isEmpty)
                      EmptyPanel(
                        'Your bag is empty.',
                        'Add a pair before reviewing checkout.',
                        'Shop footwear',
                        () => visit(context, '/shop'),
                      )
                    else if (width >= 840 &&
                        MediaQuery.textScalerOf(context).scale(16) < 24)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: items),
                          const SizedBox(width: 42),
                          Expanded(flex: 5, child: summary),
                        ],
                      )
                    else ...[
                      items,
                      const SizedBox(height: 24),
                      summary,
                    ],
                  ],
                ),
              ),
            ),
          ),
          const StoreFooter(),
        ],
      ),
    );
  }

  Widget _total(String name, double amount, {bool emphasis = false}) {
    final style = TextStyle(
      color: emphasis ? lime : canvas,
      fontSize: emphasis ? 20 : 15,
      fontWeight: emphasis ? FontWeight.w700 : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(name, style: style),
          Text(money(amount), style: style),
        ],
      ),
    );
  }
}
