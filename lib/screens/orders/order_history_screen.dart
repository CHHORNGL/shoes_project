import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AppStore>().orders;
    return StoreShell(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
            children: [
              const PageIntro('Your history', 'ORDERS.'),
              const SizedBox(height: 20),
              if (orders.isEmpty)
                EmptyPanel(
                  'No orders yet.',
                  'Orders saved on this device appear here.',
                  'Browse shoes',
                  () => visit(context, '/shop'),
                ),
              for (final order in orders) ...[
                const Divider(),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    order.id,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${order.date.toLocal().toString().split(" ").first}   /   ${order.status.name}   /   ${money(order.total)}',
                  ),
                  children: [
                    for (final item in order.items)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SizedBox(
                          width: 52,
                          child: ProductPhoto(item.shoe.image),
                        ),
                        title: Text(item.shoe.name),
                        subtitle: Text(
                          'Size ${item.size}   /   Qty ${item.quantity}',
                        ),
                        trailing: Text(money(item.quantity * item.shoe.price)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
