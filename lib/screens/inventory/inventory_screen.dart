import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/models/product.dart';
import 'package:shoplite/providers/shop_provider.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(LucideIcons.package, size: 24),
            const SizedBox(width: 12),
            const Text('Inventory KES'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () => _showAddProductDialog(context),
              icon: const Icon(LucideIcons.plus, size: 16),
              label: const Text('Add Item'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                minimumSize: const Size(120, 45),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
              decoration: InputDecoration(
                hintText: 'Search (Rice, Sugar, Soap...)',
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('PRODUCT LIST', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary, fontSize: 12, letterSpacing: 1)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                  child: Text('${shop.products.length} Items', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: shop.isLoading
                ? const Center(child: CircularProgressIndicator())
                : shop.products.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: shop.products.length,
                        itemBuilder: (context, index) {
                          final product = shop.products[index];
                          return _buildProductItem(context, product, currencyFormat);
                        },
                      ),
          ),
          _buildInventoryValueCard(shop, currencyFormat),
        ],
      ),
    );
  }

  Widget _buildProductItem(BuildContext context, Product product, NumberFormat currencyFormat) {
    final isLowStock = product.currentStock <= product.minStock;
    final basePrice = product.units.isNotEmpty ? product.units.first.price : 0.0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(16)),
                child: Icon(_getCategoryIcon(product.name), color: const Color(0xFF22C55E)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                        if (isLowStock) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(8)),
                            child: const Text('LOW STOCK', style: TextStyle(color: Color(0xFFEF4444), fontSize: 8, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ],
                    ),
                    Text(product.category ?? 'Daily Essential', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(currencyFormat.format(basePrice), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                  Text('per ${product.unitType}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AVAILABLE STOCK', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1)),
                  Text('${product.currentStock} ${product.unitType}', 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isLowStock ? const Color(0xFFEF4444) : Colors.black)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showManageStockDialog(context, product),
                icon: Icon(isLowStock ? LucideIcons.packagePlus : LucideIcons.edit, size: 16, color: isLowStock ? const Color(0xFFB45309) : Colors.black),
                label: Text(isLowStock ? 'Restock' : 'Manage', style: TextStyle(color: isLowStock ? const Color(0xFFB45309) : Colors.black, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLowStock ? const Color(0xFFFFF7ED) : const Color(0xFFF9FAFB),
                  minimumSize: const Size(120, 50),
                  elevation: 0,
                  side: BorderSide(color: isLowStock ? const Color(0xFFFFEDD5) : const Color(0xFFE5E7EB)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryValueCard(ShopProvider shop, NumberFormat currencyFormat) {
    // Simplified value calculation: sum of (currentStock * baseUnit price)
    double totalValue = 0;
    for (var p in shop.products) {
      if (p.units.isNotEmpty) {
        totalValue += p.currentStock * p.units.first.price;
      }
    }

    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daily Inventory Value', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(12)),
                child: const Icon(LucideIcons.banknote, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(currencyFormat.format(totalValue), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text('+2.5% from yesterday', style: TextStyle(color: Color(0xFF22C55E), fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String name) {
    name = name.toLowerCase();
    if (name.contains('rice')) return LucideIcons.leaf;
    if (name.contains('sugar')) return LucideIcons.droplets;
    if (name.contains('soap')) return LucideIcons.hand;
    if (name.contains('oil')) return LucideIcons.flame;
    return LucideIcons.package;
  }

  void _showAddProductDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddProductSheet(),
    );
  }

  void _showManageStockDialog(BuildContext context, Product product) {
    final controller = TextEditingController(text: product.currentStock.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Manage Stock - ${product.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Current Stock (${product.unitType})'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<ShopProvider>().updateStock(product.id, double.parse(controller.text));
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.package2, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 24),
          const Text('No items yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Start building your shop catalog', style: TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

class AddProductSheet extends StatefulWidget {
  const AddProductSheet({super.key});

  @override
  State<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends State<AddProductSheet> {
  final _nameController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _minStockController = TextEditingController(text: '5');
  String _selectedUnitType = 'kg';
  final List<PriceUnit> _units = [];
  final _unitLabelController = TextEditingController();
  final _unitPriceController = TextEditingController();
  final _unitValueController = TextEditingController(text: '1.0');

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add New Item', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'Item Name (e.g. Premium Rice)'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Initial Stock'),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedUnitType,
                    underline: const SizedBox(),
                    items: ['kg', 'units', 'litres', 'pieces']
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedUnitType = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Pricing & Units', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ..._units.map((u) => ListTile(
                title: Text(u.label),
                subtitle: Text('Value: ${u.valueInBase} $_selectedUnitType'),
                trailing: Text('KES ${u.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
                contentPadding: EdgeInsets.zero,
              )),
            Row(
              children: [
                Expanded(flex: 2, child: TextField(controller: _unitLabelController, decoration: const InputDecoration(hintText: 'Label'))),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: TextField(controller: _unitPriceController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Price'))),
                const SizedBox(width: 8),
                Expanded(flex: 1, child: TextField(controller: _unitValueController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Val'))),
                IconButton.filled(onPressed: _addUnit, icon: const Icon(LucideIcons.plus)),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveProduct,
              child: const Text('Save Item'),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _addUnit() {
    if (_unitLabelController.text.isNotEmpty && _unitPriceController.text.isNotEmpty) {
      setState(() {
        _units.add(PriceUnit(
          label: _unitLabelController.text,
          price: double.parse(_unitPriceController.text),
          valueInBase: double.parse(_unitValueController.text),
        ));
        _unitLabelController.clear();
        _unitPriceController.clear();
        _unitValueController.text = '1.0';
      });
    }
  }

  void _saveProduct() {
    if (_nameController.text.isNotEmpty && _units.isNotEmpty) {
      context.read<ShopProvider>().addProduct(
            name: _nameController.text,
            units: List.from(_units),
            unitType: _selectedUnitType,
            initialStock: double.parse(_stockController.text),
            minStock: double.parse(_minStockController.text),
          );
      Navigator.pop(context);
    }
  }
}
