import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/food_provider.dart';
import '../../widgets/food_card.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});
  @override State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<FoodProvider>().loadFavourites());
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FoodProvider>();
    return Scaffold(
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: const Text('Favourites',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textDark)),
          ),
          const Divider(height: 1),
          Expanded(
            child: fp.favourites.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_border, size: 46, color: AppColors.error),
                    ),
                    const SizedBox(height: 16),
                    const Text('No favourites yet',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    const Text('Save your favourite dishes here',
                      style: TextStyle(color: AppColors.textMedium)),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: () => fp.loadFavourites(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: fp.favourites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) =>
                      FoodCard(item: fp.favourites[i], horizontal: true),
                  ),
                ),
          ),
        ]),
      ),
    );
  }
}
