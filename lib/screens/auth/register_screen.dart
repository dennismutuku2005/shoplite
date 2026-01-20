import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/models/shop_config.dart';
import 'package:shoplite/providers/auth_provider.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _shopNameController = TextEditingController();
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
              'Create Account',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start managing your shop today',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 40),
            _buildField('Full Name', 'Enter your full name', _nameController),
            const SizedBox(height: 20),
            _buildField('Shop Name', 'Enter shop name', _shopNameController),
            const SizedBox(height: 20),
            _buildField('Phone Number', 'Enter your phone number', _phoneController, keyboardType: TextInputType.phone),
            const SizedBox(height: 20),
            _buildField(
              'Create Secure PIN',
              'Set a 6-digit PIN',
              _pinController,
              isPassword: true,
              isVisible: _isPinVisible,
              onToggleVisibility: () => setState(() => _isPinVisible = !_isPinVisible),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _handleRegister,
              child: const Text('Create Account'),
            ),
            const SizedBox(height: 24),
            const Text(
              'By signing up, you agree to our Terms and Privacy Policy',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 32),
            TextButton(
              onPressed: () {}, // Already have account? Log In
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                  children: [
                    TextSpan(text: 'Already have an account? '),
                    TextSpan(
                      text: 'Log In',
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

  void _handleRegister() {
    if (_nameController.text.isEmpty ||
        _shopNameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _pinController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final config = ShopConfig(
      ownerName: _nameController.text,
      shopName: _shopNameController.text,
      phoneNumber: _phoneController.text,
      pin: _pinController.text,
    );

    context.read<AuthProvider>().register(config);
  }
}
