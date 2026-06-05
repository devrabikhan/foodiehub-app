import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addrCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _paymentMethod = 'cash';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user?.address != null) _addrCtrl.text = user!.address!;
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await ApiService.checkout(
        _addrCtrl.text.trim(), _paymentMethod,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim());
      if (!mounted) return;
      setState(() => _loading = false);
      if (res['success'] == true) {
        context.read<CartProvider>().reset();
        _showSuccess(res['order']['id']);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(res['message'] ?? 'Checkout failed'),
          backgroundColor: AppColors.error));
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString()), backgroundColor: AppColors.error));
    }
  }

  void _showSuccess(int orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.15), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle, size: 52, color: AppColors.success),
            ),
            const SizedBox(height: 20),
            const Text('Order Placed!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Order #$orderId has been placed.\nWe\'ll have it ready soon!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMedium)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
              child: const Text('Back to Home'),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() { _addrCtrl.dispose(); _notesCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Order Summary ──────────────────────────────
            _Section(
              title: 'Order Summary',
              child: Column(children: [
                ...cart.items.map((i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: Text('${i.name} × ${i.quantity}',
                      style: const TextStyle(fontSize: 13))),
                    Text('\$${i.lineTotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                )),
                const Divider(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Delivery Fee', style: TextStyle(color: AppColors.textMedium)),
                  Text('\$${cart.deliveryFee.toStringAsFixed(2)}'),
                ]),
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('\$${cart.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w700,
                      color: AppColors.primary, fontSize: 17)),
                ]),
              ]),
            ),
            const SizedBox(height: 20),

            // ── Delivery Address ───────────────────────────
            _Section(
              title: 'Delivery Address',
              child: TextFormField(
                controller: _addrCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Enter your delivery address...',
                  prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.textMedium),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Address required' : null,
              ),
            ),
            const SizedBox(height: 20),

            // ── Payment Method ─────────────────────────────
            _Section(
              title: 'Payment Method',
              child: Column(children: [
                _PayOption(value: 'cash', label: 'Cash on Delivery',
                  icon: Icons.money, selected: _paymentMethod,
                  onTap: (v) => setState(() => _paymentMethod = v)),
                const SizedBox(height: 10),
                _PayOption(value: 'card', label: 'Credit / Debit Card',
                  icon: Icons.credit_card, selected: _paymentMethod,
                  onTap: (v) => setState(() => _paymentMethod = v)),
                const SizedBox(height: 10),
                _PayOption(value: 'wallet', label: 'Digital Wallet',
                  icon: Icons.account_balance_wallet_outlined, selected: _paymentMethod,
                  onTap: (v) => setState(() => _paymentMethod = v)),
              ]),
            ),
            const SizedBox(height: 20),

            // ── Notes ──────────────────────────────────────
            _Section(
              title: 'Order Notes (optional)',
              child: TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Special requests, delivery notes...',
                  prefixIcon: Icon(Icons.note_outlined, color: AppColors.textMedium)),
              ),
            ),
            const SizedBox(height: 28),

            ElevatedButton(
              onPressed: _loading ? null : _placeOrder,
              child: _loading
                ? const SizedBox(width: 24, height: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Place Order • \$${cart.total.toStringAsFixed(2)}'),
            ),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: AppColors.cardShadow,
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15,
        color: AppColors.textDark)),
      const SizedBox(height: 12),
      child,
    ]),
  );
}

class _PayOption extends StatelessWidget {
  const _PayOption({required this.value, required this.label, required this.icon,
    required this.selected, required this.onTap});
  final String value, label, selected;
  final IconData icon;
  final Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    final active = value == selected;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.primary.withOpacity(0.08) : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? AppColors.primary : AppColors.divider, width: 1.5),
        ),
        child: Row(children: [
          Icon(icon, color: active ? AppColors.primary : AppColors.textMedium, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(label,
            style: TextStyle(fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              color: active ? AppColors.primary : AppColors.textDark))),
          if (active) const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
        ]),
      ),
    );
  }
}
