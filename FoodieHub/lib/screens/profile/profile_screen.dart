import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/food_provider.dart';
import '../../services/api_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ── Edit Profile ──────────────────────────────────────────
  void _showEditProfile() {
    final user = context.read<AuthProvider>().user!;
    final nameCtrl  = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone ?? '');
    final addrCtrl  = TextEditingController(text: user.address ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20,
          MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Edit Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
          ]),
          const SizedBox(height: 16),
          TextField(controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline, color: AppColors.textMedium))),
          const SizedBox(height: 12),
          TextField(controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone',
              prefixIcon: Icon(Icons.phone_outlined, color: AppColors.textMedium))),
          const SizedBox(height: 12),
          TextField(controller: addrCtrl, maxLines: 2,
            decoration: const InputDecoration(labelText: 'Address',
              prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.textMedium))),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await context.read<AuthProvider>().updateProfile({
                'name': nameCtrl.text, 'phone': phoneCtrl.text, 'address': addrCtrl.text,
              });
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(ok ? 'Profile updated!' : 'Update failed'),
                backgroundColor: ok ? AppColors.success : AppColors.error));
            },
            child: const Text('Save Changes'),
          ),
        ]),
      ),
    );
  }

  // ── Change Password ───────────────────────────────────────
  void _showChangePassword() {
    final currCtrl = TextEditingController();
    final newCtrl  = TextEditingController();
    final confCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20,
          MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Change Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
          ]),
          const SizedBox(height: 16),
          TextField(controller: currCtrl, obscureText: true,
            decoration: const InputDecoration(labelText: 'Current Password',
              prefixIcon: Icon(Icons.lock_outline, color: AppColors.textMedium))),
          const SizedBox(height: 12),
          TextField(controller: newCtrl, obscureText: true,
            decoration: const InputDecoration(labelText: 'New Password',
              prefixIcon: Icon(Icons.lock_open_outlined, color: AppColors.textMedium))),
          const SizedBox(height: 12),
          TextField(controller: confCtrl, obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm New Password',
              prefixIcon: Icon(Icons.lock_open_outlined, color: AppColors.textMedium))),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              if (newCtrl.text != confCtrl.text) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Passwords do not match'), backgroundColor: AppColors.error));
                return;
              }
              Navigator.pop(ctx);
              final ok = await context.read<AuthProvider>().changePassword(
                currCtrl.text, newCtrl.text);
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(ok ? 'Password changed!' : 'Failed to change password'),
                backgroundColor: ok ? AppColors.success : AppColors.error));
            },
            child: const Text('Change Password'),
          ),
        ]),
      ),
    );
  }

  // ── Delete Account ────────────────────────────────────────
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('This will permanently deactivate your account. Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().deleteAccount();
              if (mounted) Navigator.pushAndRemoveUntil(context,
                MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ── Logout ────────────────────────────────────────────────
  void _logout() async {
    await context.read<AuthProvider>().logout();
    context.read<CartProvider>().reset();
    if (mounted) Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(children: [
            // ── Header ───────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(children: [
                Container(
                  width: 84, height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15),
                      blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: const Icon(Icons.person, size: 44, color: AppColors.primary),
                ),
                const SizedBox(height: 14),
                Text(user?.name ?? '', style: const TextStyle(
                  color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(user?.email ?? '',
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                if (user?.phone != null) ...[
                  const SizedBox(height: 4),
                  Text(user!.phone!, style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13)),
                ],
              ]),
            ),

            const SizedBox(height: 20),

            // ── Options ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [
                _Card(children: [
                  _Tile(icon: Icons.edit_outlined, label: 'Edit Profile', onTap: _showEditProfile),
                  _Divider(),
                  _Tile(icon: Icons.lock_outline, label: 'Change Password', onTap: _showChangePassword),
                ]),
                const SizedBox(height: 14),
                _Card(children: [
                  _Tile(icon: Icons.receipt_long_outlined, label: 'Order History',
                    onTap: () => _showOrderHistory(context)),
                ]),
                const SizedBox(height: 14),
                _Card(children: [
                  _Tile(icon: Icons.logout, label: 'Logout',
                    color: AppColors.primary, onTap: _logout),
                  _Divider(),
                  _Tile(icon: Icons.delete_forever_outlined, label: 'Delete Account',
                    color: AppColors.error, onTap: _confirmDelete),
                ]),
              ]),
            ),
            const SizedBox(height: 28),
            const Text('Foodie Hub v1.0.0',
              style: TextStyle(color: AppColors.textLight, fontSize: 12)),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }
}

void _showOrderHistory(BuildContext context) async {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => DraggableScrollableSheet(
      expand: false, maxChildSize: 0.85, initialChildSize: 0.6,
      builder: (ctx, ctrl) => _OrderHistorySheet(scrollController: ctrl),
    ),
  );
}

class _OrderHistorySheet extends StatefulWidget {
  const _OrderHistorySheet({required this.scrollController});
  final ScrollController scrollController;
  @override State<_OrderHistorySheet> createState() => _OrderHistorySheetState();
}

class _OrderHistorySheetState extends State<_OrderHistorySheet> {
  List<dynamic> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await ApiService.getOrders();
    setState(() { _orders = res['orders'] ?? []; _loading = false; });
  }

  String _statusColor(String s) {
    switch (s) {
      case 'delivered': return '✅';
      case 'cancelled': return '❌';
      case 'preparing': return '👨‍🍳';
      case 'out_for_delivery': return '🛵';
      default: return '⏳';
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    const SizedBox(height: 12),
    Container(width: 40, height: 4,
      decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
    const SizedBox(height: 16),
    const Text('Order History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
    const SizedBox(height: 12),
    Expanded(
      child: _loading
        ? const Center(child: CircularProgressIndicator())
        : _orders.isEmpty
          ? const Center(child: Text('No orders yet', style: TextStyle(color: AppColors.textMedium)))
          : ListView.separated(
              controller: widget.scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final o = _orders[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: AppColors.cardShadow),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Order #${o['id']}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('${_statusColor(o['status'])} ${o['status'].toString().replaceAll('_', ' ')}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
                    ]),
                    Text('\$${double.parse(o['total_amount'].toString()).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w700,
                        color: AppColors.primary, fontSize: 16)),
                  ]),
                );
              },
            ),
    ),
  ]);
}

class _Card extends StatelessWidget {
  const _Card({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      boxShadow: AppColors.cardShadow),
    child: Column(children: children),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.onTap, this.color});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 38, height: 38,
      decoration: BoxDecoration(
        color: (color ?? AppColors.primary).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color ?? AppColors.primary, size: 20),
    ),
    title: Text(label, style: TextStyle(fontWeight: FontWeight.w500,
      color: color ?? AppColors.textDark)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.textLight),
    onTap: onTap,
  );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Divider(
    height: 1, indent: 68, endIndent: 16, color: AppColors.divider);
}
