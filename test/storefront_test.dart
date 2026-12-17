import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shoes_project/main.dart';
import 'package:shoes_project/state/app_store.dart';
import 'package:shoes_project/state/shoe_provider.dart';

void main() {
  final store = AppStore.instance;
  Future<void> start(WidgetTester tester, String route, double width) async {
    await store.resetForTesting();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    tester.binding.platformDispatcher.defaultRouteNameTestValue = route;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppStore>.value(value: store),
          ChangeNotifierProvider<ShoeProvider>(create: (_) => ShoeProvider()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final width in [320, 375, 390, 768, 1024, 1440, 1920]) {
    testWidgets('home and catalog fit at $width px', (tester) async {
      await start(tester, '/shop', width.toDouble());
      expect(find.text('ALL SHOES.'), findsOneWidget);
      Navigator.of(tester.element(find.text('ALL SHOES.'))).pushNamed('/');
      await tester.pumpAndSettle();
      expect(find.text('MADE TO'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('size selection, favourites and bag survive review', (
    tester,
  ) async {
    await start(tester, '/product/Nike%20Jordan', 375);
    expect(find.text('Select a size to add'), findsOneWidget);
    await tester.tap(find.text('40'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save pair'));
    await tester.tap(find.text('Save pair'));
    await tester.pumpAndSettle();
    expect(store.favourites.single.name, 'Nike Jordan');
    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();
    expect(store.cartItems.single.size, 40);
    await tester.tap(find.text('View bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(store.cartItems.single.quantity, 2);
    await tester.tap(find.text('Review checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Online payment unavailable'), findsOneWidget);
    expect(store.orders, isEmpty);
    await store.load();
    expect(store.cartItems.single.quantity, 2);
  });

  testWidgets('filters combine with search and reset', (tester) async {
    await start(tester, '/search', 390);
    await tester.enterText(find.byType(TextField), 'jordan');
    await tester.pumpAndSettle();
    expect(find.text('1 pair'), findsOneWidget);
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('43'));
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();
    expect(find.text('No pairs found.'), findsOneWidget);
    await tester.ensureVisible(find.text('Clear filters'));
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('8 pairs'), findsOneWidget);
  });
}
