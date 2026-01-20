import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/models/debtor.dart';
import 'package:shoplite/providers/shop_provider.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class DebtorsScreen extends StatefulWidget {
  const DebtorsScreen({super.key});

  @override
  State<DebtorsScreen> createState() => _DebtorsScreenState();
}

class _DebtorsScreenState extends State<DebtorsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);
    final filteredDebtorsList = shop.debtors
        .where((d) => d.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(LucideIcons.wallet, size: 24),
            const SizedBox(width: 12),
            const Text('Debtors List'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () => _showAddDebtorDialog(context),
              icon: const Icon(LucideIcons.userPlus, size: 16),
              label: const Text('Add Debtor'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                minimumSize: const Size(120, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search customer name...',
                prefixIcon: const Icon(LucideIcons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: _buildSummaryCard('TOTAL OWED', currencyFormat.format(shop.totalOwed))),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard('TOTAL DEBTORS', '${shop.debtors.length} Persons')),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('ACTIVE DEBTS', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary, fontSize: 12, letterSpacing: 1)),
                Text('Last updated today', style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.6), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filteredDebtorsList.isEmpty
                ? const Center(child: Text('No debtors found'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredDebtorsList.length,
                    itemBuilder: (context, index) {
                      final debtor = filteredDebtorsList[index];
                      return _buildDebtorTile(context, debtor, currencyFormat);
                    },
                  ),
          ),
          _buildRecoveryAlert(),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildDebtorTile(BuildContext context, Debtor debtor, NumberFormat currencyFormat) {
    final initials = debtor.name.split(' ').map((n) => n[0]).take(2).join().toUpperCase();
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.primary.withOpacity(0.1),
            child: Text(initials, style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(debtor.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(currencyFormat.format(debtor.totalOwed), style: const TextStyle(color: AppTheme.error, fontWeight: FontWeight.bold, fontSize: 18)),
                Text('SINCE: ${DateFormat('dd MMM').format(debtor.lastDebtDate).toUpperCase()}', 
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _showSettleDialog(context, debtor),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              minimumSize: const Size(100, 40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Settle', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryAlert() {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD1FAE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Credit Recovery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Icon(LucideIcons.history, size: 16, color: Color(0xFF10B981)),
            ],
          ),
          const SizedBox(height: 8),
          Text('You collected KES 1,200 in debts today. Great job tracking!', 
            style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.8), fontSize: 14)),
        ],
      ),
    );
  }

  void _showAddDebtorDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Debtor'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Customer Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<ShopProvider>().addDebtor(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showSettleDialog(BuildContext context, Debtor debtor) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Settle Debt - ${debtor.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Amount Paid (KES)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<ShopProvider>().settleDebt(debtor.id, double.parse(controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text('Settle'),
          ),
        ],
      ),
    );
  }
}
