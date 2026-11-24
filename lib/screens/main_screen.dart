import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'home/home_screen.dart';
import 'cart/cart_screen.dart';
import 'favourite/favourite_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  final int startIndex;
  const MainScreen({super.key, this.startIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int currentIndex;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.startIndex;
    _pages = [
      const HomeScreen(),
      FavouriteScreen(onBackToHome: _goToHome),
      CartScreen(onBackToHome: _goToHome),
      const ProfileScreen(),
    ];
  }

  void _goToHome() {
    setState(() => currentIndex = 0);
  }

  @override
  void didUpdateWidget(covariant MainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startIndex != oldWidget.startIndex) {
      setState(() => currentIndex = widget.startIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && currentIndex != 0) {
          _goToHome();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: currentIndex,
            children: _pages,
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 15,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.white,
            elevation: 0,
            currentIndex: currentIndex,
            selectedItemColor: Colors.blue,
            unselectedItemColor: const Color(0xff8E8E93),
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            type: BottomNavigationBarType.fixed,
            onTap: (index) {
              setState(() => currentIndex = index);
            },
            items: [
              BottomNavigationBarItem(
                icon: const Padding(
                  padding: EdgeInsets.only(bottom: 3),
                  child: Icon(LucideIcons.home, size: 22),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xffEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(LucideIcons.home, size: 22, color: Colors.blue),
                ),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: const Padding(
                  padding: EdgeInsets.only(bottom: 3),
                  child: Icon(LucideIcons.heart, size: 22),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xffEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(LucideIcons.heart, size: 22, color: Colors.blue),
                ),
                label: "Favourite",
              ),
              BottomNavigationBarItem(
                icon: const Padding(
                  padding: EdgeInsets.only(bottom: 3),
                  child: Icon(LucideIcons.shoppingBag, size: 22),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xffEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(LucideIcons.shoppingBag, size: 22, color: Colors.blue),
                ),
                label: "Cart",
              ),
              BottomNavigationBarItem(
                icon: const Padding(
                  padding: EdgeInsets.only(bottom: 3),
                  child: Icon(LucideIcons.user, size: 22),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xffEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(LucideIcons.user, size: 22, color: Colors.blue),
                ),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
