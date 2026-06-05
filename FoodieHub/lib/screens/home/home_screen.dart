import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../constants/app_colors.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/food_provider.dart';
import '../../widgets/food_card.dart';
import '../cart/cart_screen.dart';
import '../menu/menu_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fp = context.read<FoodProvider>();
      if (fp.categories.isEmpty) fp.loadCategories();
      if (fp.featuredItems.isEmpty) fp.loadFeatured();
      if (fp.allItems.isEmpty) fp.loadFoodItems();
    });
  }

  void _onSearch(String v) {
    setState(() => _searching = v.isNotEmpty);
    context.read<FoodProvider>().loadFoodItems(search: v.trim().isEmpty ? null : v.trim());
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth     = context.watch<AuthProvider>();
    final fp       = context.watch<FoodProvider>();
    final cart     = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              fp.loadCategories(), fp.loadFeatured(), fp.loadFoodItems(),
            ]);
          },
          child: CustomScrollView(
            slivers: [
              // ── Header ──────────────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Hey, ${auth.user?.name.split(' ').first ?? 'Foodie'} 👋',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700,
                            color: AppColors.textDark)),
                        const SizedBox(height: 2),
                        const Text('What are you craving today?',
                          style: TextStyle(fontSize: 13, color: AppColors.textMedium)),
                      ]),
                      badges.Badge(
                        showBadge: cart.itemCount > 0,
                        badgeContent: Text('${cart.itemCount}',
                          style: const TextStyle(color: Colors.white, fontSize: 10)),
                        badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.error),
                        child: IconButton(
                          onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CartScreen())),
                          icon: const Icon(Icons.shopping_cart_outlined, size: 28),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    // ── Search bar ──────────────────────────
                    TextField(
                      controller: _searchCtrl,
                      onChanged: _onSearch,
                      decoration: InputDecoration(
                        hintText: 'Search food, restaurants...',
                        prefixIcon: const Icon(Icons.search, color: AppColors.textMedium),
                        suffixIcon: _searching
                          ? IconButton(
                              icon: const Icon(Icons.close, color: AppColors.textMedium),
                              onPressed: () {
                                _searchCtrl.clear();
                                _onSearch('');
                              })
                          : null,
                        fillColor: AppColors.background,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        hintStyle: const TextStyle(color: AppColors.textLight),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ]),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // ── Show search results if searching ────────────
              if (_searching) ...[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: Text('Search Results (${fp.filteredItems.length})',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                fp.loading
                  ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
                  : fp.filteredItems.isEmpty
                    ? SliverToBoxAdapter(
                        child: Center(
                          child: Column(children: [
                            const Icon(Icons.search_off, size: 60, color: AppColors.textLight),
                            const SizedBox(height: 12),
                            Text('No results for "${_searchCtrl.text}"',
                              style: const TextStyle(color: AppColors.textMedium)),
                          ]),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: FoodCard(item: fp.filteredItems[i], horizontal: true),
                            ),
                            childCount: fp.filteredItems.length,
                          ),
                        ),
                      ),
              ] else ...[
                // ── Categories ───────────────────────────────
                SliverToBoxAdapter(child: _SectionHeader(
                  title: 'Categories',
                  onSeeAll: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MenuScreen())),
                )),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                SliverToBoxAdapter(
                  child: fp.categories.isEmpty
                    ? _ShimmerRow()
                    : SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: fp.categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (_, i) => _CategoryChip(category: fp.categories[i]),
                        ),
                      ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // ── Featured Today ───────────────────────────
                SliverToBoxAdapter(child: _SectionHeader(
                  title: '⭐ Featured Today',
                  onSeeAll: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MenuScreen())),
                )),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                SliverToBoxAdapter(
                  child: fp.featuredItems.isEmpty
                    ? _ShimmerRow()
                    : SizedBox(
                        height: 240,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: fp.featuredItems.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (_, i) => FoodCard(item: fp.featuredItems[i]),
                        ),
                      ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // ── All Items ────────────────────────────────
                SliverToBoxAdapter(child: _SectionHeader(title: 'All Items', onSeeAll: null)),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                fp.loading
                  ? const SliverToBoxAdapter(
                      child: Center(child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      )))
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: FoodCard(item: fp.allItems[i], horizontal: true),
                          ),
                          childCount: fp.allItems.length,
                        ),
                      ),
                    ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll});
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark)),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll,
            child: const Text('See All', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});
  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => MenuScreen(initialCategoryId: category.id))),
      child: Column(children: [
        Container(
          width: 62, height: 62,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: category.image != null
              ? CachedNetworkImage(imageUrl: category.image!, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.fastfood, color: AppColors.primary))
              : const Icon(Icons.fastfood, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 6),
        Text(category.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}

class _ShimmerRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            width: 70, height: 90,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
