import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/models/product.dart';
import 'package:shoplite/models/sale.dart';
import 'package:shoplite/providers/shop_provider.dart';
import 'package:shoplite/screens/sales/checkout_screen.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final List<SaleItem> _cart = [];
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final filteredProducts = shop.products
        .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('New Sale'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search products...',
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
          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(child: Text('No products found'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return _buildProductTile(context, product, currencyFormat);
                    },
                  ),
          ),
          if (_cart.isNotEmpty) _buildCartSummary(context),
        ],
      ),
    );
  }

  Widget _buildProductTile(BuildContext context, Product product, NumberFormat currencyFormat) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: ExpansionTile(
        title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${product.currentStock} ${product.unitType} available', 
          style: TextStyle(color: product.currentStock <= product.minStock ? AppTheme.error : AppTheme.textSecondary, fontSize: 12)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: const Icon(LucideIcons.package, color: Colors.black),
        ),
        children: product.units.map((unit) {
          return ListTile(
            title: Text(unit.label),
            trailing: Text(currencyFormat.format(unit.price), style: const TextStyle(fontWeight: FontWeight.bold)),
            onTap: () => _addToCart(product, unit),
          );
        }).toList(),
      ),
    );
  }

  void _addToCart(Product product, PriceUnit unit) {
    setState(() {
      final existingIndex = _cart.indexWhere((item) =>
          item.productId == product.id && item.unitLabel == unit.label);

      if (existingIndex >= 0) {
        _cart[existingIndex] = SaleItem(
          productId: product.id,
          productName: product.name,
          unitLabel: unit.label,
          pricePerUnit: unit.price,
          quantity: _cart[existingIndex].quantity + 1,
          baseValue: unit.valueInBase,
        );
      } else {
        _cart.add(SaleItem(
          productId: product.id,
          productName: product.name,
          unitLabel: unit.label,
          pricePerUnit: unit.price,
          quantity: 1,
          baseValue: unit.valueInBase,
        ));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added 1 ${unit.label} of ${product.name} to sale'),
        duration: const Duration(milliseconds: 500),
      ),
    );
  }

  Widget _buildCartSummary(BuildContext context) {
    final total = _cart.fold(0.0, (sum, item) => sum + item.total);
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${_cart.length} Products', style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
                    Text(currencyFormat.format(total),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.black)),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CheckoutScreen(items: _cart, total: total)),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(180, 56),
                    backgroundColor: AppTheme.primary,
                  ),
                  child: const Text('Confirm Sale'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
