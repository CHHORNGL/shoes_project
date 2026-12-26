import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shoes_project/main.dart';
import 'package:shoes_project/data/shoe_data.dart';
import 'package:shoes_project/models/collection.dart';
import 'package:shoes_project/models/shoe.dart';
import 'package:shoes_project/screens/details/details_screen.dart';
import 'package:shoes_project/services/shoe_api_service.dart';
import 'package:shoes_project/state/app_store.dart';
import 'package:shoes_project/state/shoe_provider.dart';
import 'package:shoes_project/widgets/shoe_card.dart';

class _TestInventory extends ShoeApiService {
  _TestInventory() : super(baseUrl: 'http://localhost');
  List<Shoe> inventory = [];
  @override
  Future<List<Shoe>> fetchShoes() async => inventory;
}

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

  for (final width in [320, 375, 390, 768, 1024, 1280, 1440, 1920, 2560]) {
    testWidgets('home and catalog fit at $width px', (tester) async {
      await start(tester, '/shop', width.toDouble());
      expect(find.text('ALL SHOES.'), findsOneWidget);
      Navigator.of(tester.element(find.text('ALL SHOES.'))).pushNamed('/');
      await tester.pumpAndSettle();
      expect(find.text('MADE TO'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('saved product follows stock removal and recovery', (
    tester,
  ) async {
    final api = _TestInventory()..inventory = [shoes.first];
    final catalog = ShoeProvider(apiService: api);
    addTearDown(catalog.dispose);
    await store.resetForTesting();
    store.toggleFavourite(shoes.first);
    await catalog.loadShoes();
    tester.binding.platformDispatcher.defaultRouteNameTestValue = productRoute(
      shoes.first,
    );
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppStore>.value(value: store),
          ChangeNotifierProvider<ShoeProvider>.value(value: catalog),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    final size = find.text('40');
    await tester.ensureVisible(size);
    await tester.tap(size);
    await tester.pumpAndSettle();
    expect(find.text('Add to bag'), findsOneWidget);
    api.inventory = [];
    await catalog.loadShoes();
    await tester.pumpAndSettle();
    expect(find.text('Currently unavailable'), findsOneWidget);
    expect(size, findsNothing);
    expect(store.favourites.single.name, shoes.first.name);
    api.inventory = [shoes.first];
    await catalog.loadShoes();
    await tester.pumpAndSettle();
    expect(size, findsOneWidget);
    expect(find.text('Select a size to add'), findsOneWidget);
  });

  testWidgets('inventory refresh clears an unavailable size on open details', (
    tester,
  ) async {
    await store.resetForTesting();
    Future<void> show(Shoe shoe) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppStore>.value(
          value: store,
          child: MaterialApp(home: DetailsScreen(shoe: shoe)),
        ),
      );
      await tester.pumpAndSettle();
    }

    final shoe = shoes.first;
    await show(shoe);
    await tester.ensureVisible(find.text('40'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('40'));
    await tester.pumpAndSettle();
    expect(find.text('Add to bag'), findsOneWidget);
    await show(
      Shoe(name: shoe.name, image: shoe.image, price: shoe.price, sizes: [41]),
    );
    expect(find.text('Select a size to add'), findsOneWidget);
    expect(store.cartItems, isEmpty);
  });

  testWidgets(
    'catalog product action opens details and supports back navigation',
    (tester) async {
      await start(tester, '/shop', 390);
      final product = find.bySemanticsLabel('View Nike Jordan').first;
      expect(product, findsOneWidget);
      await tester.ensureVisible(product);
      await tester.pumpAndSettle();
      await tester.tap(product);
      await tester.pumpAndSettle();
      expect(find.text('Select size'), findsOneWidget);
      Navigator.of(tester.element(find.text('Select size'))).pushNamed('/shop');
      await tester.pumpAndSettle();
      expect(find.text('ALL SHOES.'), findsOneWidget);
      Navigator.of(tester.element(find.text('ALL SHOES.'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Select size'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'native product navigation returns to the collection',
    (tester) async {
      await start(tester, '/shop', 390);
      await tester.tap(find.bySemanticsLabel('View Nike Jordan').first);
      await tester.pumpAndSettle();
      expect(find.text('Select size'), findsOneWidget);
      if (Theme.of(tester.element(find.text('Select size'))).platform ==
          TargetPlatform.iOS) {
        await tester.dragFrom(const Offset(1, 340), const Offset(330, 0));
      } else {
        await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();
      expect(find.text('ALL SHOES.'), findsOneWidget);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('the selected card photo travels into the detail page', (
    tester,
  ) async {
    await start(tester, '/shop', 1024);
    final source = find.descendant(
      of: find.byType(ShoeCard).first,
      matching: find.byType(Hero),
    );
    final tag = tester.widget<Hero>(source).tag;
    final startBounds = tester.getRect(source);
    await tester.tap(find.bySemanticsLabel('View Nike Jordan').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    final photo = find.byWidgetPredicate(
      (w) => w is Image && w.semanticLabel == 'Nike Jordan',
    );
    final flyingBounds = tester.getRect(photo);
    await tester.pumpAndSettle();
    final endBounds = tester.getRect(photo);
    expect(tester.widget<Hero>(find.byType(Hero)).tag, same(tag));
    expect(flyingBounds, isNot(startBounds));
    expect(flyingBounds, isNot(endBounds));
  });

  testWidgets(
    'reduced motion opens the shoe directly and keeps the size controls',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await start(tester, '/shop', 390);
      expect(find.byType(Hero), findsNothing);
      await tester.tap(find.bySemanticsLabel('View Nike Jordan').first);
      await tester.pumpAndSettle();
      expect(find.byType(Hero), findsNothing);
      expect(find.text('40'), findsOneWidget);
    },
  );

  testWidgets('size selection, favourites and bag survive review', (
    tester,
  ) async {
    await start(tester, '/product/Nike%20Jordan', 375);
    expect(find.text('Select a size to add'), findsOneWidget);
    await tester.tap(find.text('40'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save pair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save pair'));
    await tester.pumpAndSettle();
    expect(store.favourites.single.name, 'Nike Jordan');
    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();
    expect(store.cartItems.single.size, 40);
    await tester.tap(find.text('View bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nike Jordan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('SHOPPING BAG.'), findsOneWidget);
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('8 pairs'), findsOneWidget);
  });

  testWidgets(
    'profile validates, persists and clears the email on this device',
    (tester) async {
      await start(tester, '/profile', 320);
      final field = find.byType(TextFormField);
      await tester.enterText(field, 'invalid');
      await tester.tap(find.text('Save profile'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(store.userEmail, isNull);
      await tester.enterText(field, 'shopper@example.com');
      await tester.tap(find.text('Save profile'));
      await tester.pumpAndSettle();
      await store.load();
      expect(store.userEmail, 'shopper@example.com');
      await tester.ensureVisible(find.text('Clear profile email'));
      await tester.tap(find.text('Clear profile email'));
      await tester.pumpAndSettle();
      await store.load();
      expect(store.userEmail, isNull);
      expect(store.isLoggedIn, isFalse);
    },
  );

  testWidgets('landscape onboarding can finish and cannot reopen via back', (
    tester,
  ) async {
    await start(tester, '/welcome', 844);
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    for (final action in ['Next', 'Next', 'Get Started']) {
      final target = find.text(action);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    expect(find.text('MADE TO'), findsOneWidget);
    expect(Navigator.canPop(tester.element(find.text('MADE TO'))), isFalse);
    await store.load();
    expect(store.hasSeenWelcome, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('price sorting changes the first pair in both directions', (
    tester,
  ) async {
    await start(tester, '/shop', 1200);
    await tester.tap(find.text('Featured'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: low to high').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ShoeCard>(find.byType(ShoeCard).first).shoe.name,
      'Nike Club Max',
    );
    await tester.tap(find.text('Price: low to high').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: high to low').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ShoeCard>(find.byType(ShoeCard).first).shoe.name,
      'Kobe 1 Protro',
    );
  });

  testWidgets('small phone supports large type through bag and checkout', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await start(tester, '/product/Nike%20Jordan', 320);
    final size = find.text('40');
    await tester.ensureVisible(size);
    await tester.pumpAndSettle();
    await tester.tap(size);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add to bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View bag'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Review checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Online payment unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large type keeps the spotlight and navigation usable', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await start(tester, '/shop', 320);
    Navigator.of(tester.element(find.text('ALL SHOES.'))).pushNamed('/');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Running').first);
    await tester.pumpAndSettle();
    expect(find.text('RUNNING.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
