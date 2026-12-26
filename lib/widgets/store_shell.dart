import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_store.dart';
import 'store_motion.dart';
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

void visit(BuildContext context, String route, {Object? arguments}) {
  if (ModalRoute.of(context)?.settings.name == route) return;
  Navigator.pushNamed(context, route, arguments: arguments);
}

class _DrawerLink extends StatelessWidget {
  const _DrawerLink({
    required this.title,
    required this.icon,
    required this.route,
    required this.selected,
  });

  final String title;
  final IconData icon;
  final String route;
  final bool selected;

  void activate(BuildContext context) {
    Navigator.pop(context);
    visit(context, route);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    child: Semantics(
      container: true,
      button: true,
      selected: selected,
      label: title,
      onTap: () => activate(context),
      child: ExcludeSemantics(
        child: Material(
          color: selected ? const Color(0xff30372f) : Colors.transparent,
          child: InkWell(
            onTap: () => activate(context),
            child: AnimatedContainer(
              duration: motion(context, 180),
              curve: Curves.easeOut,
              constraints: const BoxConstraints(minHeight: 50),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: selected ? lime : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: selected ? lime : const Color(0xffbdc2b8),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: selected ? canvas : const Color(0xffd5d8d0),
                        fontSize: 15,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (selected)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: lime,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _DrawerGroup extends StatelessWidget {
  const _DrawerGroup(this.heading, this.links, {this.delayMs = 0});
  final String heading;
  final Map<String, String> links;
  final int delayMs;

  @override
  Widget build(BuildContext context) => StoreEntrance(
    delayMs: delayMs,
    distance: 6,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Text(
            heading,
            style: label.copyWith(color: const Color(0xffafb4a8)),
          ),
        ),
        const SizedBox(height: 8),
        for (final entry in links.entries)
          _DrawerLink(
            title: entry.key,
            icon: switch (entry.key) {
              'Shop all' => Icons.grid_view_rounded,
              'Running' => Icons.directions_run_rounded,
              'Basketball' => Icons.sports_basketball_rounded,
              'Lifestyle' => Icons.directions_walk_rounded,
              'Saved pairs' => Icons.favorite_border_rounded,
              'Shopping bag' => Icons.shopping_bag_outlined,
              'Profile' => Icons.person_outline_rounded,
              'Orders' => Icons.receipt_long_outlined,
              _ => Icons.notifications_none_rounded,
            },
            route: entry.value,
            selected: ModalRoute.settingsOf(context)?.name == entry.value,
          ),
      ],
    ),
  );
}

class StoreShell extends StatelessWidget {
  const StoreShell({super.key, required this.body});
  final Widget body;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;
    final wide = w >= 1120 && MediaQuery.textScalerOf(context).scale(16) < 21;
    final count = context.select<AppStore, int>(
      (s) => s.cartItems.fold(0, (n, item) => n + item.quantity),
    );
    return Scaffold(
      drawer: Drawer(
        width: (size.width * .86).clamp(290, 360).toDouble(),
        shape: const RoundedRectangleBorder(),
        backgroundColor: ink,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 12, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Brand(color: canvas, size: 28),
                    IconButton(
                      tooltip: 'Close navigation',
                      color: canvas,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _DrawerGroup('THE COLLECTION', shopLinks),
                      Padding(
                        padding: EdgeInsets.fromLTRB(22, 22, 22, 14),
                        child: Divider(color: Color(0xff3d433c), height: 1),
                      ),
                      _DrawerGroup('YOUR ACCOUNT', accountLinks, delayMs: 55),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: lime,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'PHNOM PENH, CAMBODIA',
                        style: label.copyWith(color: canvas, letterSpacing: .8),
                      ),
                    ),
                  ],
                ),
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
                'INDEPENDENT SNEAKER STORE    ·    PHNOM PENH',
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
                      horizontal: wide ? gutter(w) : (w < 360 ? 8 : 12),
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
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor:
                                      ModalRoute.settingsOf(context)?.name ==
                                          e.value
                                      ? stone
                                      : null,
                                  foregroundColor: ink,
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: () => visit(context, e.value),
                                child: Text(e.key),
                              ),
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
                              backgroundColor: lime,
                              textColor: ink,
                              label: AnimatedSwitcher(
                                duration: motion(context, 170),
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(
                                      scale: animation,
                                      child: child,
                                    ),
                                child: Text(
                                  count > 99 ? '99+' : '$count',
                                  key: ValueKey(count),
                                ),
                              ),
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
        const Brand(color: lime, size: 36),
        Wrap(
          spacing: 8,
          children: [
            for (final e in {
              'Shop all': '/shop',
              'Saved pairs': '/saved',
              'Shopping bag': '/bag',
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
