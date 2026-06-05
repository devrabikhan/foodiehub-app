import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/cart_provider.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<CartProvider>().loadCart());
  }

  Future<void> _confirmDelete(int cartItemId, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text('Remove "$name" from cart?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<CartProvider>().removeItem(cartItemId);
    }
  }

  Future<void> _clearCart() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Remove all items from your cart?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await context.read<CartProvider>().clearCart();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: _clearCart,
              child: const Text('Clear', style: TextStyle(color: AppColors.error)),
            ),
        ],
      ),
      body: cart.loading
        ? const Center(child: CircularProgressIndicator())
        : cart.items.isEmpty
          ? _EmptyCart(onBrowse: () => Navigator.pop(context))
          : Column(children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final item = cart.items[i];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: AppColors.cardShadow,
                      ),
                      child: Row(children: [
                        // Image
                        ClipRRect(
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                          child: CachedNetworkImage(
                            imageUrl: item.image ?? '',
                            width: 90, height: 90, fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(width: 90,
                              color: AppColors.divider,
                              child: const Icon(Icons.fastfood, color: AppColors.textLight)),
                          ),
                        ),
                        // Details
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(item.name,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Text('\$${item.price.toStringAsFixed(2)} each',
                                style: const TextStyle(color: AppColors.textMedium, fontSize: 12)),
                              const SizedBox(height: 10),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                // Quantity stepper
                                Row(children: [
                                  _QtyBtn(
                                    icon: Icons.remove,
                                    onTap: () async {
                                      if (item.quantity == 1) {
                                        await _confirmDelete(item.id, item.name);
                                      } else {
                                        await cart.updateItem(item.id, item.quantity - 1);
                                      }
                                    },
                                  ),
                                  Container(
                                    width: 36, height: 28,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: AppColors.divider),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text('${item.quantity}',
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                  ),
                                  _QtyBtn(
                                    icon: Icons.add,
                                    onTap: () => cart.updateItem(item.id, item.quantity + 1),
                                  ),
                                ]),
                                // Line total
                                Text('\$${item.lineTotal.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.w700,
                                    color: AppColors.primary, fontSize: 15)),
                              ]),
                            ]),
                          ),
                        ),
                        // Delete
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.error),
                          onPressed: () => _confirmDelete(item.id, item.name),
                        ),
                      ]),
                    );
                  },
                ),
              ),
              // ── Order Summary ──────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 10,
                    offset: Offset(0, -4))],
                ),
                child: Column(children: [
                  _SummaryRow('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
                  const SizedBox(height: 6),
                  _SummaryRow('Delivery Fee', '\$${cart.deliveryFee.toStringAsFixed(2)}'),
                  const Divider(height: 20),
                  _SummaryRow('Total', '\$${cart.total.toStringAsFixed(2)}',
                    bold: true, color: AppColors.primary),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                    child: const Text('Proceed to Checkout'),
                  ),
                ]),
              ),
            ]),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, size: 16, color: AppColors.primary),
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.bold = false, this.color});
  final String label, value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: TextStyle(color: AppColors.textMedium,
        fontWeight: bold ? FontWeight.w700 : FontWeight.normal, fontSize: bold ? 16 : 14)),
      Text(value, style: TextStyle(fontWeight: FontWeight.w700,
        fontSize: bold ? 17 : 14, color: color ?? AppColors.textDark)),
    ],
  );
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 100, height: 100,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
        child: const Icon(Icons.shopping_cart_outlined, size: 50, color: AppColors.primary),
      ),
      const SizedBox(height: 20),
      const Text('Your cart is empty',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textDark)),
      const SizedBox(height: 8),
      const Text('Add items to start your order',
        style: TextStyle(color: AppColors.textMedium)),
      const SizedBox(height: 28),
      SizedBox(
        width: 180,
        child: ElevatedButton(onPressed: onBrowse, child: const Text('Browse Menu')),
      ),
    ]),
  );
}
