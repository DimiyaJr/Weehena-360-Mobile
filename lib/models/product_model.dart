import '../utils/constants.dart';

class PriceTier {
  const PriceTier({
    required this.name,
    required this.price,
    this.minQuantity = 0,
  });

  final String name;
  final double price;
  final double minQuantity;

  factory PriceTier.fromJson(Map<String, dynamic> json) {
    return PriceTier(
      name: json['name'] as String? ?? 'Standard',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      minQuantity: (json['min_quantity'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'price': price,
        'min_quantity': minQuantity,
      };
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.stockQuantity,
    required this.unit,
    required this.basePrice,
    this.description,
    this.lowStockThreshold = 50,
    this.criticalStockThreshold = 20,
    this.priceTiers = const [],
    this.imageUrl,
  });

  final String id;
  final String name;
  final String sku;
  final String category;
  final double stockQuantity;
  final String unit;
  final double basePrice;
  final String? description;
  final double lowStockThreshold;
  final double criticalStockThreshold;
  final List<PriceTier> priceTiers;
  final String? imageUrl;

  String get stockLevel {
    if (stockQuantity <= criticalStockThreshold) return StockLevel.critical;
    if (stockQuantity <= lowStockThreshold) return StockLevel.low;
    return StockLevel.good;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final tiers = json['price_tiers'] as List<dynamic>? ?? [];
    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      stockQuantity: (json['stock_quantity'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? 'kg',
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0,
      description: json['description'] as String?,
      lowStockThreshold:
          (json['low_stock_threshold'] as num?)?.toDouble() ?? 50,
      criticalStockThreshold:
          (json['critical_stock_threshold'] as num?)?.toDouble() ?? 20,
      priceTiers: tiers
          .map((e) => PriceTier.fromJson(e as Map<String, dynamic>))
          .toList(),
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sku': sku,
        'category': category,
        'stock_quantity': stockQuantity,
        'unit': unit,
        'base_price': basePrice,
        'description': description,
        'low_stock_threshold': lowStockThreshold,
        'critical_stock_threshold': criticalStockThreshold,
        'price_tiers': priceTiers.map((e) => e.toJson()).toList(),
        'image_url': imageUrl,
      };

  ProductModel copyWith({
    String? name,
    String? sku,
    String? category,
    double? stockQuantity,
    double? basePrice,
    String? description,
    List<PriceTier>? priceTiers,
  }) {
    return ProductModel(
      id: id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      unit: unit,
      basePrice: basePrice ?? this.basePrice,
      description: description ?? this.description,
      lowStockThreshold: lowStockThreshold,
      criticalStockThreshold: criticalStockThreshold,
      priceTiers: priceTiers ?? this.priceTiers,
      imageUrl: imageUrl,
    );
  }
}
