import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../auth/sign_in_screen.dart';
import '../cart/cart_screen.dart';
import '../main_screen.dart';
import '../notifications/notifications_screen.dart';
import '../orders/order_history_screen.dart';
import '../profile/profile_screen.dart';

class SideMenu extends StatelessWidget {
  const SideMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 36, 20, 20),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    backgroundImage: AssetImage("assets/images/profile.jpg"),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hey,",
                        style: TextStyle(color: Colors.black87, fontSize: 14),
                      ),
                      Text(
                        "Nike",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            menuItem(
              icon: LucideIcons.user,
              title: "Profile",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
            menuItem(
              icon: LucideIcons.home,
              title: "Home Page",
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainScreen(startIndex: 0),
                  ),
                  (route) => false,
                );
              },
            ),
            menuItem(
              icon: LucideIcons.shoppingBag,
              title: "My Cart",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              },
            ),
            menuItem(
              icon: LucideIcons.heart,
              title: "Favorite",
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainScreen(startIndex: 1),
                  ),
                  (route) => false,
                );
              },
            ),
            menuItem(
              icon: LucideIcons.package,
              title: "Orders",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OrderHistoryScreen()),
                );
              },
            ),
            menuItem(
              icon: LucideIcons.bell,
              title: "Notifications",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
            ),
            const Spacer(),
            menuItem(
              icon: LucideIcons.logOut,
              iconColor: Colors.black87,
              title: "Sign Out",
              onTap: () async {
                await context.read<AppStore>().logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SignInScreen(
                      redirectToOnboarding: false,
                      showBackButton: false,
                    ),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

Widget menuItem({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  Color iconColor = const Color(0xff9A9A9A),
}) {
  return ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    horizontalTitleGap: 16,
    leading: Icon(icon, color: iconColor, size: 20),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    ),
    onTap: onTap,
  );
}
