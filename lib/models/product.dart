class Product {
  final String id;
  final String name;
  final List<PriceUnit> units;
  final String? category;
  double currentStock; // Total stock in base unit (e.g., kg or pieces)
  double minStock; // For low stock alerts
  final String unitType; // e.g., "kg", "units", "litres"

  Product({
    required this.id,
    required this.name,
    required this.units,
    this.category,
    this.currentStock = 0,
    this.minStock = 5,
    required this.unitType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'currentStock': currentStock,
      'minStock': minStock,
      'unitType': unitType,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map, List<PriceUnit> units) {
    return Product(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      currentStock: (map['currentStock'] ?? 0).toDouble(),
      minStock: (map['minStock'] ?? 5).toDouble(),
      unitType: map['unitType'] ?? 'units',
      units: units,
    );
  }
}

class PriceUnit {
  final String label; // e.g., "1 kg", "1/2 kg", "Piece"
  final double price;
  final double valueInBase; // e.g., 1.0 for "1 kg", 0.5 for "1/2 kg"

  PriceUnit({
    required this.label,
    required this.price,
    required this.valueInBase,
  });

  Map<String, dynamic> toMap(String productId) {
    return {
      'productId': productId,
      'label': label,
      'price': price,
      'valueInBase': valueInBase,
    };
  }

  factory PriceUnit.fromMap(Map<String, dynamic> map) {
    return PriceUnit(
      label: map['label'],
      price: (map['price'] ?? 0).toDouble(),
      valueInBase: (map['valueInBase'] ?? 1.0).toDouble(),
    );
  }
}
