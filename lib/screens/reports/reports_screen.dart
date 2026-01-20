import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/providers/shop_provider.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Sales Reports'),
        actions: [
          IconButton(icon: const Icon(LucideIcons.sliders), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _buildReportCard('Today\'s Sales', currencyFormat.format(shop.todaySales), '+12%', true)),
                const SizedBox(width: 16),
                Expanded(child: _buildReportCard('Weekly Total', currencyFormat.format(shop.weeklySales), 'vs last week', false)),
              ],
            ),
            const SizedBox(height: 16),
            _buildMonthlyRevenueCard(currencyFormat.format(shop.monthlySales)),
            const SizedBox(height: 32),
            _buildChartPlaceholder(),
            const SizedBox(height: 32),
            const Text('Top Selling Items', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ..._buildTopSellingList(shop),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {},
                child: const Text('VIEW FULL INVENTORY REPORT', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(String title, String value, String subtext, bool isPositive) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(subtext, style: TextStyle(color: isPositive ? const Color(0xFF22C55E) : AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
              if (isPositive) const Icon(LucideIcons.trendingUp, size: 12, color: Color(0xFF22C55E)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyRevenueCard(String value) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('MONTHLY REVENUE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1)),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: const Icon(LucideIcons.banknote, color: Colors.black, size: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildChartPlaceholder() {
    return Container(
      padding: const EdgeInsets.all(24),
      height: 250,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daily Trend', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text('Last 7 Days', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) => Text(day, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold))).toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTopSellingList(ShopProvider shop) {
    // For now, use real product names from shop but placeholder numbers
    return shop.products.take(3).map((p) => ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12)),
        child: const Icon(LucideIcons.leaf, color: Color(0xFF22C55E), size: 20),
      ),
      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: const Text('42 units sold', style: TextStyle(fontSize: 12)),
      trailing: const Text('KES 12,600', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      contentPadding: EdgeInsets.zero,
    )).toList();
  }
}
