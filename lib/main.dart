import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/cart/cart_screen.dart';
import 'screens/checkout/checkout_screen.dart';
import 'screens/details/details_screen.dart';
import 'screens/favourite/favourite_screen.dart';
import 'screens/main_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/orders/order_history_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/search/search_screen.dart';
import 'state/app_store.dart';
import 'state/shoe_provider.dart';
import 'widgets/store_loading.dart';
import 'widgets/store_motion.dart';
import 'widgets/store_shell.dart';
import 'widgets/store_style.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) WidgetsBinding.instance.ensureSemantics();
  final store = AppStore.instance;
  await store.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppStore>.value(value: store),
        ChangeNotifierProvider<ShoeProvider>(
          create: (_) => ShoeProvider()..loadShoes(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'STRIDE — Footwear Store',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: canvas,
      colorScheme: const ColorScheme.light(
        primary: ink,
        secondary: olive,
        surface: canvas,
        onSurface: ink,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.zero),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
      ),
      chipTheme: const ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        selectedColor: lime,
        labelStyle: TextStyle(color: ink),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ink,
        actionTextColor: lime,
      ),
    ),
    onGenerateInitialRoutes: (name) => [
      _route(
        RouteSettings(
          name: !kIsWeb && name == '/' && !AppStore.instance.hasSeenWelcome
              ? '/welcome'
              : name,
        ),
      ),
    ],
    onGenerateRoute: _route,
  );
  Route<dynamic> _route(RouteSettings settings) {
    final parts = Uri.tryParse(settings.name ?? '/')?.pathSegments ?? [];
    final page = switch (parts) {
      [] => const MainScreen(),
      ['welcome'] => const OnboardingScreen(step: 0),
      ['welcome', '2'] => const OnboardingScreen(step: 1),
      ['welcome', '3'] => const OnboardingScreen(step: 2),
      ['shop'] => const SearchScreen(),
      ['shop', final category] => SearchScreen(category: category),
      ['search'] => const SearchScreen(focusSearch: true),
      ['bag'] => const CartScreen(),
      ['saved'] => const FavouriteScreen(),
      ['profile'] => const ProfileScreen(),
      ['checkout'] => const CheckoutScreen(),
      ['orders'] => const OrderHistoryScreen(),
      ['notifications'] => const NotificationsScreen(),
      ['product', final name] => _ProductPage(name),
      _ => const _MissingPage(),
    };
    final productFlight =
        parts.firstOrNull == 'product' && settings.arguments != null;
    final accessibility =
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
    final reduced =
        accessibility.disableAnimations || accessibility.reduceMotion;
    if (!kIsWeb && !reduced) {
      return MaterialPageRoute(settings: settings, builder: (_) => page);
    }
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, _, _) => Title(
        title: parts.isEmpty
            ? 'STRIDE — Footwear Store'
            : '${parts.last} | STRIDE',
        color: ink,
        child: page,
      ),
      transitionDuration: reduced
          ? Duration.zero
          : Duration(milliseconds: productFlight ? 330 : 180),
      reverseTransitionDuration: Duration(
        milliseconds: reduced
            ? 0
            : productFlight
            ? 260
            : 160,
      ),
      transitionsBuilder: (context, animation, _, child) {
        if (prefersReducedMotion(context)) return child;
        return FadeTransition(
          opacity: animation.drive(
            CurveTween(
              curve: productFlight ? Curves.easeOutCubic : Curves.easeOutQuad,
            ),
          ),
          child: child,
        );
      },
    );
  }
}

class _ProductPage extends StatelessWidget {
  const _ProductPage(this.name);
  final String name;
  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ShoeProvider>();
    final store = context.watch<AppStore>();
    final current = catalog.shoes.where((s) => s.name == name).firstOrNull;
    final item =
        current ??
        [
          ...store.favourites,
          ...store.cartItems.map((i) => i.shoe),
        ].where((s) => s.name == name).firstOrNull;
    if (item != null) {
      return DetailsScreen(
        shoe: item,
        available: current != null || !catalog.hasLiveCatalog,
      );
    }
    if (catalog.isLoading) {
      return const StoreShell(body: LoadingProduct());
    }
    return const _MissingPage();
  }
}

class _MissingPage extends StatelessWidget {
  const _MissingPage();
  @override
  Widget build(BuildContext context) => StoreShell(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: EmptyPanel(
          'Page unavailable.',
          'Explore the current footwear collection.',
          'Shop all',
          () => visit(context, '/shop'),
        ),
      ),
    ),
  );
}
