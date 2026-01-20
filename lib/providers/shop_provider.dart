import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/debtor.dart';
import '../services/database_service.dart';

class ShopProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<Sale> _sales = [];
  List<Debtor> _debtors = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  List<Sale> get sales => _sales;
  List<Debtor> get debtors => _debtors;
  bool get isLoading => _isLoading;

  ShopProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    _products = await DatabaseService.instance.getProducts();
    _sales = await DatabaseService.instance.getSales();
    _debtors = await DatabaseService.instance.getDebtors();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct({
    required String name,
    required List<PriceUnit> units,
    required String unitType,
    double initialStock = 0,
    double minStock = 5,
    String? category,
  }) async {
    final product = Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      units: units,
      unitType: unitType,
      currentStock: initialStock,
      minStock: minStock,
      category: category,
    );
    await DatabaseService.instance.addProduct(product);
    await loadData();
  }

  Future<void> updateStock(String productId, double newStock) async {
    // Find product and update
    final product = _products.firstWhere((p) => p.id == productId);
    product.currentStock = newStock;
    await DatabaseService.instance.addProduct(product);
    await loadData();
  }

  Future<void> deleteProduct(String id) async {
    await DatabaseService.instance.deleteProduct(id);
    await loadData();
  }

  Future<void> completeSale(Sale sale) async {
    await DatabaseService.instance.saveSale(sale);
    
    // If it's a credit sale, add debt record
    if (sale.debtorId != null) {
      await DatabaseService.instance.addDebtRecord(DebtRecord(
        id: 'DEBT${sale.id}',
        debtorId: sale.debtorId!,
        saleId: sale.id,
        amount: sale.totalAmount,
        date: sale.dateTime,
      ));
    }
    
    await loadData();
  }

  // Debtor methods
  Future<void> addDebtor(String name) async {
    final debtor = Debtor(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      totalOwed: 0,
      lastDebtDate: DateTime.now(),
    );
    await DatabaseService.instance.saveDebtor(debtor);
    await loadData();
  }

  Future<void> settleDebt(String debtorId, double amount) async {
    await DatabaseService.instance.settleDebt(debtorId, amount);
    await loadData();
  }

  // Statistics
  double get todaySales {
    final now = DateTime.now();
    return _sales
        .where((s) =>
            s.dateTime.year == now.year &&
            s.dateTime.month == now.month &&
            s.dateTime.day == now.day &&
            s.paymentStatus == PaymentStatus.successful)
        .fold(0, (sum, item) => sum + item.totalAmount);
  }

  double get weeklySales {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return _sales
        .where((s) => s.dateTime.isAfter(weekAgo) && s.paymentStatus == PaymentStatus.successful)
        .fold(0, (sum, item) => sum + item.totalAmount);
  }

  double get monthlySales {
    final now = DateTime.now();
    return _sales
        .where((s) =>
            s.dateTime.year == now.year &&
            s.dateTime.month == now.month &&
            s.paymentStatus == PaymentStatus.successful)
        .fold(0, (sum, item) => sum + item.totalAmount);
  }

  double get totalOwed {
    return _debtors.fold(0, (sum, d) => sum + d.totalOwed);
  }

  int get pendingInvoicesCount {
    return _sales.where((s) => s.paymentStatus == PaymentStatus.pending).length;
  }

  double get pendingPayments {
    return _sales
        .where((s) => s.paymentStatus == PaymentStatus.pending)
        .fold(0, (sum, item) => sum + item.totalAmount);
  }

  List<Product> get lowStockProducts {
    return _products.where((p) => p.currentStock <= p.minStock).toList();
  }
}
