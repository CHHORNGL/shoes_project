import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_store.dart';
import 'store_style.dart';

const shopLinks = {
  'Shop all': '/shop',
  'Running': '/shop/Running',
  'Basketball': '/shop/Basketball',
  'Lifestyle': '/shop/Lifestyle',
};
const accountLinks = {
  'Saved pairs': '/saved',
  'Shopping bag': '/bag',
  'Profile': '/profile',
  'Orders': '/orders',
  'Notifications': '/notifications',
};

void visit(BuildContext context, String route) {
  if (ModalRoute.of(context)?.settings.name == route) {
    Navigator.pushReplacementNamed(context, route);
    return;
  }
  Navigator.pushNamed(context, route);
}

class StoreShell extends StatelessWidget {
  const StoreShell({super.key, required this.body});
  final Widget body;
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1120 && MediaQuery.textScalerOf(context).scale(16) < 21;
    final count = context.select<AppStore, int>(
      (s) => s.cartItems.fold(0, (n, item) => n + item.quantity),
    );
    return Scaffold(
      drawer: Drawer(
        shape: const RoundedRectangleBorder(),
        backgroundColor: canvas,
        child: SafeArea(
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 12, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Brand(),
                    CloseButton(onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              const Divider(),
              for (final entry in {...shopLinks, ...accountLinks}.entries)
                ListTile(
                  title: Text(entry.key),
                  trailing: const Icon(Icons.north_east, size: 16),
                  onTap: () {
                    Navigator.pop(context);
                    visit(context, entry.value);
                  },
                ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: ink,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              alignment: Alignment.center,
              child: Text(
                'SNEAKER STORE    /    PHNOM PENH, KH',
                style: label.copyWith(color: Colors.white, fontSize: 9.5),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: canvas,
                border: Border(bottom: BorderSide(color: hairline)),
              ),
              height: wide ? 74 : 59,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1640),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? gutter(w) : 8,
                    ),
                    child: Row(
                      children: [
                        if (!wide)
                          Builder(
                            builder: (c) => IconButton(
                              tooltip: 'Open menu',
                              icon: const Icon(Icons.menu),
                              onPressed: () => Scaffold.of(c).openDrawer(),
                            ),
                          ),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wide
                                ? 194
                                : (w - 170).clamp(64, 160).toDouble(),
                          ),
                          child: TextButton(
                            style: TextButton.styleFrom(foregroundColor: ink),
                            onPressed: () => visit(context, '/'),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Brand(size: wide ? 34 : 27),
                            ),
                          ),
                        ),
                        if (wide) ...[
                          const SizedBox(width: 36),
                          for (final e in shopLinks.entries)
                            TextButton(
                              onPressed: () => visit(context, e.value),
                              child: Text(e.key),
                            ),
                        ],
                        const Spacer(),
                        IconButton(
                          tooltip: 'Search shoes',
                          icon: const Icon(Icons.search),
                          onPressed: () => visit(context, '/search'),
                        ),
                        if (wide)
                          IconButton(
                            tooltip: 'Saved pairs',
                            icon: const Icon(Icons.favorite_border),
                            onPressed: () => visit(context, '/saved'),
                          ),
                        IconButton(
                          tooltip: 'Shopping bag ($count)',
                          icon: ExcludeSemantics(
                            child: Badge(
                              isLabelVisible: count > 0,
                              label: Text('$count'),
                              child: const Icon(Icons.shopping_bag_outlined),
                            ),
                          ),
                          onPressed: () => visit(context, '/bag'),
                        ),
                        if (wide)
                          IconButton(
                            tooltip: 'Profile',
                            icon: const Icon(Icons.person_outline),
                            onPressed: () => visit(context, '/profile'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                role: SemanticsRole.main,
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StoreFooter extends StatelessWidget {
  const StoreFooter({super.key});
  @override
  Widget build(BuildContext context) => Container(
    color: ink,
    width: double.infinity,
    padding: EdgeInsets.symmetric(
      horizontal: gutter(MediaQuery.sizeOf(context).width),
      vertical: 32,
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 22,
      runSpacing: 16,
      children: [
        const Brand(color: canvas),
        Wrap(
          spacing: 8,
          children: [
            for (final e in {
              'Shop all': '/shop',
              'Saved pairs': '/saved',
              'Orders': '/orders',
            }.entries)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: canvas),
                onPressed: () => visit(context, e.value),
                child: Text(e.key),
              ),
          ],
        ),
        Text(
          'Phnom Penh, Cambodia',
          style: label.copyWith(
            color: const Color(0xffced1c9),
            letterSpacing: .3,
          ),
        ),
      ],
    ),
  );
}
