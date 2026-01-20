import 'package:flutter/material.dart';
import 'package:shoplite/models/sale.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class CheckoutSuccessScreen extends StatelessWidget {
  final Sale sale;

  const CheckoutSuccessScreen({super.key, required this.sale});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Sale Confirmed'),
        leading: const SizedBox(),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
              child: const Icon(LucideIcons.x, size: 16),
            ),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.check, size: 40, color: Color(0xFF22C55E)),
              ),
              const SizedBox(height: 32),
              const Text('Checkout Success', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('The transaction has been completed.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
              const SizedBox(height: 48),
              _buildTransactionCard(currencyFormat),
              const SizedBox(height: 60),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(LucideIcons.share2, size: 20),
                label: const Text('Share Receipt'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  minimumSize: const Size(double.infinity, 64),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                icon: const Icon(LucideIcons.shoppingCart, size: 20, color: Colors.black),
                label: const Text('Start New Sale', style: TextStyle(color: Colors.black)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 64),
                  side: BorderSide(color: Colors.grey.shade200),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(NumberFormat currencyFormat) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          const Text('Total Amount Received', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
          const SizedBox(height: 12),
          Text(currencyFormat.format(sale.totalAmount), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800)),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          _buildRow('Payment Method', sale.paymentMethod.name.toUpperCase(), LucideIcons.banknote),
          const SizedBox(height: 16),
          _buildRow('Transaction ID', '#${sale.id.substring(sale.id.length - 8).toUpperCase()}', null),
          const SizedBox(height: 16),
          _buildRow('Date & Time', DateFormat('MMM dd, h:mm a').format(sale.dateTime), null),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, IconData? icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
        Row(
          children: [
            if (icon != null) ...[Icon(icon, size: 16, color: const Color(0xFF22C55E)), const SizedBox(width: 8)],
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
