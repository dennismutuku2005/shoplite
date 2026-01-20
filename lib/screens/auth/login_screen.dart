import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/providers/auth_provider.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _pinController = TextEditingController();
  bool _isPinVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(LucideIcons.store, size: 40),
            ),
            const SizedBox(height: 32),
            const Text(
              'Welcome Back',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Manage your shop inventory & sales',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 60),
            _buildField('Phone Number', 'Enter your phone number', _phoneController, keyboardType: TextInputType.phone),
            const SizedBox(height: 24),
            _buildField(
              'Secure PIN',
              'Enter your PIN',
              _pinController,
              isPassword: true,
              isVisible: _isPinVisible,
              onToggleVisibility: () => setState(() => _isPinVisible = !_isPinVisible),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _handleLogin,
              child: const Text('Log In'),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Forgot PIN?',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ),
            const SizedBox(height: 48),
            TextButton(
              onPressed: () {
                // Should show register though RootHandler handles it if config is null
              },
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                  children: [
                    TextSpan(text: "Don't have an account? "),
                    TextSpan(
                      text: 'Create Account',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, String hint, TextEditingController controller,
      {bool isPassword = false, bool isVisible = false, VoidCallback? onToggleVisibility, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword && !isVisible,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 18),
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(isVisible ? LucideIcons.eye : LucideIcons.eyeOff),
                    onPressed: onToggleVisibility,
                  )
                : null,
          ),
        ),
      ],
    );
  }

  void _handleLogin() async {
    final success = await context.read<AuthProvider>().login(
          _phoneController.text,
          _pinController.text,
        );

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid phone number or PIN')),
      );
    }
  }
}
