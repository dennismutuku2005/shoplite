import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/models/sale.dart';
import 'package:shoplite/models/debtor.dart';
import 'package:shoplite/providers/shop_provider.dart';
import 'package:shoplite/screens/sales/checkout_success_screen.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class CheckoutScreen extends StatefulWidget {
  final List<SaleItem> items;
  final double total;

  const CheckoutScreen({super.key, required this.items, required this.total});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.cash;
  final _phoneController = TextEditingController();
  String? _selectedDebtorId;
  bool _isProcessing = false;
  bool _isCreditSale = false;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sale Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...widget.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${item.quantity}x ${item.productName} (${item.unitLabel})'),
                      Text(currencyFormat.format(item.total)),
                    ],
                  ),
                )),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Amount', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(currencyFormat.format(widget.total),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primary)),
              ],
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Credit Sale?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Switch(
                  value: _isCreditSale,
                  onChanged: (val) => setState(() => _isCreditSale = val),
                  activeColor: AppTheme.primary,
                ),
              ],
            ),
            if (_isCreditSale) ...[
              const SizedBox(height: 16),
              const Text('Select Debtor', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: DropdownButton<String>(
                  value: _selectedDebtorId,
                  isExpanded: true,
                  underline: const SizedBox(),
                  hint: const Text('Choose a customer'),
                  items: shop.debtors
                      .map((d) => DropdownMenuItem(value: d.id, child: Text(d.name)))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedDebtorId = val),
                ),
              ),
            ] else ...[
              const SizedBox(height: 24),
              const Text('Select Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildPaymentMethodTile(PaymentMethod.mpesa, 'M-Pesa STK Push', LucideIcons.smartphone),
              _buildPaymentMethodTile(PaymentMethod.cash, 'Cash', LucideIcons.banknote),
              _buildPaymentMethodTile(PaymentMethod.bankTransfer, 'Bank Transfer / Manual', LucideIcons.landmark),
              if (_selectedMethod == PaymentMethod.mpesa) ...[
                const SizedBox(height: 24),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: 'Customer Phone Number (for STK Push)',
                    prefixIcon: Icon(LucideIcons.phone),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 48),
            _isProcessing
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _handlePayment,
                    child: Text(_isCreditSale ? 'Confirm Credit Sale' : (_selectedMethod == PaymentMethod.mpesa ? 'Send M-Pesa Request' : 'Complete Sale')),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile(PaymentMethod method, String label, IconData icon) {
    final isSelected = _selectedMethod == method;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primary.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isSelected ? AppTheme.primary : Colors.grey.shade200, width: 2),
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? AppTheme.primary : AppTheme.textSecondary),
        title: Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        onTap: () => setState(() => _selectedMethod = method),
      ),
    );
  }

  void _handlePayment() async {
    if (_isCreditSale && _selectedDebtorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a debtor')));
      return;
    }
    if (!_isCreditSale && _selectedMethod == PaymentMethod.mpesa && _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter customer phone number')));
      return;
    }

    setState(() => _isProcessing = true);

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 1));

    final sale = Sale(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dateTime: DateTime.now(),
      items: widget.items,
      totalAmount: widget.total,
      paymentMethod: _isCreditSale ? PaymentMethod.cash : _selectedMethod, // Using cash as placeholder for credit internal index if needed
      paymentStatus: (!_isCreditSale && _selectedMethod == PaymentMethod.cash) ? PaymentStatus.successful : PaymentStatus.pending,
      customerPhone: _selectedMethod == PaymentMethod.mpesa ? _phoneController.text : null,
      transactionRef: _selectedMethod == PaymentMethod.mpesa ? 'MP${DateTime.now().millisecondsSinceEpoch}' : null,
      debtorId: _isCreditSale ? _selectedDebtorId : null,
    );

    await context.read<ShopProvider>().completeSale(sale);

    setState(() => _isProcessing = false);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CheckoutSuccessScreen(sale: sale)),
      );
    }
  }
}
