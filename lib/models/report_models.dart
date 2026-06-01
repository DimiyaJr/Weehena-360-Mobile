class SalesReportRow {
  const SalesReportRow({
    required this.date,
    required this.orderCount,
    required this.revenue,
    required this.itemsSold,
  });

  final DateTime date;
  final int orderCount;
  final double revenue;
  final double itemsSold;

  factory SalesReportRow.fromJson(Map<String, dynamic> json) {
    return SalesReportRow(
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      orderCount: (json['order_count'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0,
      itemsSold: (json['items_sold'] as num?)?.toDouble() ?? 0,
    );
  }
}

class TopProductReport {
  const TopProductReport({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.revenue,
  });

  final String productId;
  final String productName;
  final double quantitySold;
  final double revenue;

  factory TopProductReport.fromJson(Map<String, dynamic> json) {
    return TopProductReport(
      productId: json['product_id']?.toString() ?? '',
      productName: json['product_name'] as String? ?? '',
      quantitySold: (json['quantity_sold'] as num?)?.toDouble() ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DayEndReport {
  const DayEndReport({
    required this.date,
    required this.ordersCompleted,
    required this.totalRevenue,
    required this.cashCollected,
    required this.pendingCollections,
  });

  final DateTime date;
  final int ordersCompleted;
  final double totalRevenue;
  final double cashCollected;
  final double pendingCollections;

  factory DayEndReport.fromJson(Map<String, dynamic> json) {
    return DayEndReport(
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      ordersCompleted: (json['orders_completed'] as num?)?.toInt() ?? 0,
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0,
      cashCollected: (json['cash_collected'] as num?)?.toDouble() ?? 0,
      pendingCollections:
          (json['pending_collections'] as num?)?.toDouble() ?? 0,
    );
  }
}
