import 'package:material_ui/material_ui.dart';

import 'cart/cart_screen.dart';
import 'favourite/favourite_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key, this.startIndex = 0});
  final int startIndex;
  @override
  Widget build(BuildContext context) => switch (startIndex) {
    1 => const FavouriteScreen(),
    2 => const CartScreen(),
    3 => const ProfileScreen(),
    _ => const HomeScreen(),
  };
}
