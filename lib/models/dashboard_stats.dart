class DashboardStats {
  const DashboardStats({
    required this.totalProducts,
    required this.lowStockItems,
    required this.todaysOrders,
    required this.todaysRevenue,
    this.revenueTrend = const [],
  });

  final int totalProducts;
  final int lowStockItems;
  final int todaysOrders;
  final double todaysRevenue;
  final List<RevenueDataPoint> revenueTrend;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final trend = json['revenue_trend'] as List<dynamic>? ?? [];
    return DashboardStats(
      totalProducts: (json['total_products'] as num?)?.toInt() ?? 0,
      lowStockItems: (json['low_stock_items'] as num?)?.toInt() ?? 0,
      todaysOrders: (json['todays_orders'] as num?)?.toInt() ?? 0,
      todaysRevenue: (json['todays_revenue'] as num?)?.toDouble() ?? 0,
      revenueTrend: trend
          .map((e) => RevenueDataPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'total_products': totalProducts,
        'low_stock_items': lowStockItems,
        'todays_orders': todaysOrders,
        'todays_revenue': todaysRevenue,
        'revenue_trend': revenueTrend.map((e) => e.toJson()).toList(),
      };
}

class RevenueDataPoint {
  const RevenueDataPoint({required this.date, required this.amount});

  final DateTime date;
  final double amount;

  factory RevenueDataPoint.fromJson(Map<String, dynamic> json) {
    return RevenueDataPoint(
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'amount': amount,
      };
}
