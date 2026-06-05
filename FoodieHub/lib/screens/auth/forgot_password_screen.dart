import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/api_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ApiService.forgotPassword(_emailCtrl.text.trim());
      setState(() { _sent = true; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    }
  }

  @override
  void dispose() { _emailCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _sent ? _sentView() : _formView(),
      ),
    );
  }

  Widget _sentView() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 90, height: 90,
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.mark_email_read, size: 48, color: AppColors.success),
      ),
      const SizedBox(height: 24),
      const Text('Check your email', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Text('We sent a password reset link to\n${_emailCtrl.text}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textMedium, fontSize: 15)),
      const SizedBox(height: 32),
      ElevatedButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Back to Sign In'),
      ),
    ],
  );

  Widget _formView() => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        const Icon(Icons.lock_reset, size: 56, color: AppColors.primary),
        const SizedBox(height: 20),
        const Text('Reset Password', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text("Enter your email and we'll send you a reset link.",
          style: TextStyle(color: AppColors.textMedium, fontSize: 14)),
        const SizedBox(height: 32),
        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            prefixIcon: Icon(Icons.email_outlined, color: AppColors.textMedium)),
          validator: (v) => v == null || !v.contains('@') ? 'Valid email required' : null,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _loading ? null : _send,
          child: _loading
            ? const SizedBox(width: 24, height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Text('Send Reset Link'),
        ),
      ],
    ),
  );
}
