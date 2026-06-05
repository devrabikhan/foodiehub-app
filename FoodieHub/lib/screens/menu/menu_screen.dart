import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/food_provider.dart';
import '../../widgets/food_card.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, this.initialCategoryId});
  final int? initialCategoryId;
  @override State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialCategoryId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fp = context.read<FoodProvider>();
      if (fp.categories.isEmpty) fp.loadCategories();
      fp.loadFoodItems(categoryId: _selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FoodProvider>();
    final isNested = widget.initialCategoryId != null;

    return Scaffold(
      appBar: isNested
        ? AppBar(title: Text(fp.categories
            .firstWhere((c) => c.id == _selected, orElse: () => fp.categories.first).name))
        : null,
      body: SafeArea(
        child: Column(children: [
          // ── App bar (when used as tab) ─────────────────────
          if (!isNested)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: const Align(
                alignment: Alignment.centerLeft,
                child: Text('Menu', style: TextStyle(fontSize: 22,
                  fontWeight: FontWeight.w700, color: AppColors.textDark)),
              ),
            ),

          // ── Category filter tabs ───────────────────────────
          if (fp.categories.isNotEmpty)
            Container(
              color: Colors.white,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(children: [
                  _Tab(label: 'All', selected: _selected == null,
                    onTap: () { setState(() => _selected = null); fp.loadFoodItems(); }),
                  ...fp.categories.map((c) => _Tab(
                    label: c.name,
                    selected: _selected == c.id,
                    onTap: () { setState(() => _selected = c.id); fp.loadFoodItems(categoryId: c.id); },
                  )),
                ]),
              ),
            ),

          const Divider(height: 1, color: AppColors.divider),

          // ── Food items list ────────────────────────────────
          Expanded(
            child: fp.loading
              ? const Center(child: CircularProgressIndicator())
              : fp.filteredItems.isEmpty
                ? const Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.no_food, size: 60, color: AppColors.textLight),
                      SizedBox(height: 12),
                      Text('No items found', style: TextStyle(color: AppColors.textMedium)),
                    ]))
                : RefreshIndicator(
                    onRefresh: () => fp.loadFoodItems(categoryId: _selected),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: fp.filteredItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) =>
                        FoodCard(item: fp.filteredItems[i], horizontal: true),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : AppColors.divider),
        ),
        child: Text(label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textMedium,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          )),
      ),
    );
  }
}
