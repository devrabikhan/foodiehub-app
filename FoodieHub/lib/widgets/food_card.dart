import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../models/models.dart';
import '../providers/cart_provider.dart';
import '../providers/food_provider.dart';

class FoodCard extends StatelessWidget {
  const FoodCard({super.key, required this.item, this.horizontal = false});
  final FoodItemModel item;
  final bool horizontal;

  void _addToCart(BuildContext ctx) async {
    final cart = ctx.read<CartProvider>();
    final ok = await cart.addItem(item.id, 1);
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(ok ? '${item.name} added to cart!' : (cart.error ?? 'Error')),
      backgroundColor: ok ? AppColors.success : AppColors.error,
      duration: const Duration(seconds: 1),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return horizontal ? _HCard(item: item, onAdd: () => _addToCart(context))
        : _VCard(item: item, onAdd: () => _addToCart(context));
  }
}

class _VCard extends StatelessWidget {
  const _VCard({required this.item, required this.onAdd});
  final FoodItemModel item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FoodProvider>().isFavourite(item.id);
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: CachedNetworkImage(
              imageUrl: item.image ?? '',
              height: 130, width: double.infinity, fit: BoxFit.cover,
              placeholder: (_, __) => Container(height: 130, color: AppColors.divider,
                child: const Center(child: CircularProgressIndicator(strokeWidth: 1.5))),
              errorWidget: (_, __, ___) => Container(height: 130, color: AppColors.divider,
                child: const Icon(Icons.fastfood, size: 40, color: AppColors.textLight)),
            ),
          ),
          Positioned(top: 8, right: 8,
            child: GestureDetector(
              onTap: () => context.read<FoodProvider>().toggleFavourite(item.id),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                  size: 18, color: isFav ? AppColors.error : AppColors.textMedium),
              ),
            ),
          ),
          if (item.isFeatured)
            Positioned(top: 8, left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(20)),
                child: const Text('Featured', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ),
        ]),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(children: [
              RatingBarIndicator(
                rating: item.rating, itemSize: 12, itemCount: 5,
                itemBuilder: (_, __) => const Icon(Icons.star, color: AppColors.secondary),
              ),
              const SizedBox(width: 4),
              Text('${item.rating}', style: const TextStyle(fontSize: 11, color: AppColors.textMedium)),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('\$${item.price.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 30, height: 30,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.add, color: Colors.white, size: 18),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _HCard extends StatelessWidget {
  const _HCard({required this.item, required this.onAdd});
  final FoodItemModel item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FoodProvider>().isFavourite(item.id);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
          child: CachedNetworkImage(
            imageUrl: item.image ?? '',
            width: 100, height: 100, fit: BoxFit.cover,
            placeholder: (_, __) => Container(width: 100, color: AppColors.divider),
            errorWidget: (_, __, ___) => Container(width: 100, color: AppColors.divider,
              child: const Icon(Icons.fastfood, color: AppColors.textLight)),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 4),
              Text(item.description ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('\$${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 16)),
                Row(children: [
                  GestureDetector(
                    onTap: () => context.read<FoodProvider>().toggleFavourite(item.id),
                    child: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                      size: 20, color: isFav ? AppColors.error : AppColors.textMedium),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: onAdd,
                    child: Container(
                      width: 30, height: 30,
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.add, color: Colors.white, size: 18),
                    ),
                  ),
                ]),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}
