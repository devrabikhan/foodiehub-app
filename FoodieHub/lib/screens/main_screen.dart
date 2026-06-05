import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/cart_provider.dart';
import 'home/home_screen.dart';
import 'menu/menu_screen.dart';
import 'cart/cart_screen.dart';
import 'favourites/favourites_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.initialIndex = 0});
  final int initialIndex;
  @override State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final _screens = const [HomeScreen(), MenuScreen(), FavouritesScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().itemCount;
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x18000000), blurRadius: 12, offset: Offset(0, -3))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded,
                  label: 'Home', index: 0, current: _currentIndex,
                  onTap: () => setState(() => _currentIndex = 0)),
                _NavItem(icon: Icons.restaurant_menu_outlined, activeIcon: Icons.restaurant_menu,
                  label: 'Menu', index: 1, current: _currentIndex,
                  onTap: () => setState(() => _currentIndex = 1)),
                // Cart button — navigates to CartScreen (not in nav stack)
                GestureDetector(
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CartScreen())),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    badges.Badge(
                      showBadge: cartCount > 0,
                      badgeContent: Text('$cartCount',
                        style: const TextStyle(color: Colors.white, fontSize: 10)),
                      badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.error),
                      child: const Icon(Icons.shopping_cart_outlined,
                        size: 26, color: AppColors.textMedium),
                    ),
                    const SizedBox(height: 3),
                    const Text('Cart', style: TextStyle(fontSize: 11, color: AppColors.textMedium)),
                  ]),
                ),
                _NavItem(icon: Icons.favorite_border, activeIcon: Icons.favorite,
                  label: 'Favourites', index: 2, current: _currentIndex,
                  onTap: () => setState(() => _currentIndex = 2)),
                _NavItem(icon: Icons.person_outline, activeIcon: Icons.person,
                  label: 'Profile', index: 3, current: _currentIndex,
                  onTap: () => setState(() => _currentIndex = 3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.activeIcon, required this.label,
    required this.index, required this.current, required this.onTap});
  final IconData icon, activeIcon;
  final String label;
  final int index, current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return GestureDetector(
      onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(active ? activeIcon : icon, size: 26,
          color: active ? AppColors.primary : AppColors.textMedium),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(fontSize: 11,
          color: active ? AppColors.primary : AppColors.textMedium,
          fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
      ]),
    );
  }
}
