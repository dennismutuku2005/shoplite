import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/models/shop_config.dart';
import 'package:shoplite/providers/auth_provider.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _shopNameController = TextEditingController();
  final _mpesaTillController = TextEditingController();
  final _mpesaPaybillController = TextEditingController();
  final _bankAccountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final config = context.read<AuthProvider>().config;
    if (config != null) {
      _shopNameController.text = config.shopName;
      _mpesaTillController.text = config.mpesaTill ?? '';
      _mpesaPaybillController.text = config.mpesaPaybill ?? '';
      _bankAccountController.text = config.bankAccount ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Shop Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildField('Shop Name', _shopNameController),
            const SizedBox(height: 32),
            const Text('Payment Configuration', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Configure how you receive payments', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 24),
            _buildField('M-Pesa Till Number', _mpesaTillController, keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            _buildField('M-Pesa Paybill Number', _mpesaPaybillController, keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            _buildField('Bank Account Details', _bankAccountController),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _saveSettings,
              child: const Text('Save Settings'),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => context.read<AuthProvider>().logout(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                side: const BorderSide(color: Colors.red),
                foregroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Log Out'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: 'Enter $label'),
        ),
      ],
    );
  }

  void _saveSettings() {
    final auth = context.read<AuthProvider>();
    final currentConfig = auth.config!;
    final newConfig = ShopConfig(
      shopName: _shopNameController.text,
      ownerName: currentConfig.ownerName,
      phoneNumber: currentConfig.phoneNumber,
      pin: currentConfig.pin,
      mpesaTill: _mpesaTillController.text,
      mpesaPaybill: _mpesaPaybillController.text,
      bankAccount: _bankAccountController.text,
    );
    auth.register(newConfig); // Re-saves config
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved successfully')));
  }
}
