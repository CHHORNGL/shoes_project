import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = [...store.notificationsToday, ...store.notificationsYesterday]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return StoreShell(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
            children: [
              const PageIntro('Store updates', 'NOTIFICATIONS.'),
              const SizedBox(height: 20),
              if (items.isEmpty)
                EmptyPanel(
                  'You are up to date.',
                  'Order updates appear here.',
                  'Browse shoes',
                  () => visit(context, '/shop'),
                )
              else ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: store.clearNotifications,
                    child: const Text('Clear all'),
                  ),
                ),
                for (final item in items)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    tileColor: item.isRead ? canvas : stone,
                    leading: SizedBox(
                      width: 45,
                      child: ProductPhoto(item.image),
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        fontWeight: item.isRead
                            ? FontWeight.normal
                            : FontWeight.bold,
                      ),
                    ),
                    subtitle: Text('${item.subtitle}\n${item.timeLabel}'),
                    onTap: () => store.markNotificationAsRead(item),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
