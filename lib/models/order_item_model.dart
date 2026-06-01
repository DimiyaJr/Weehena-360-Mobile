class OrderItemModel {
  const OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.loadedQuantity,
    this.finalWeight,
    this.unit = 'kg',
  });

  final String id;
  final String productId;
  final String productName;
  final double quantity;
  final double unitPrice;
  final double? loadedQuantity;
  final double? finalWeight;
  final String unit;

  double get lineTotal => quantity * unitPrice;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      productName: json['product_name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      loadedQuantity: (json['loaded_quantity'] as num?)?.toDouble(),
      finalWeight: (json['final_weight'] as num?)?.toDouble(),
      unit: json['unit'] as String? ?? 'kg',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'product_name': productName,
        'quantity': quantity,
        'unit_price': unitPrice,
        'loaded_quantity': loadedQuantity,
        'final_weight': finalWeight,
        'unit': unit,
      };

  OrderItemModel copyWith({
    double? quantity,
    double? loadedQuantity,
    double? finalWeight,
  }) {
    return OrderItemModel(
      id: id,
      productId: productId,
      productName: productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice,
      loadedQuantity: loadedQuantity ?? this.loadedQuantity,
      finalWeight: finalWeight ?? this.finalWeight,
      unit: unit,
    );
  }
}
