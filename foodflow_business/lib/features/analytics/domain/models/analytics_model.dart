class DailySalesData {
  final String dayLabel;
  final double revenue;
  final int orderCount;

  const DailySalesData({
    required this.dayLabel,
    required this.revenue,
    required this.orderCount,
  });
}

class TopSellingItem {
  final String productId;
  final String name;
  final int quantitySold;
  final double totalRevenue;

  const TopSellingItem({
    required this.productId,
    required this.name,
    required this.quantitySold,
    required this.totalRevenue,
  });
}

class BusinessAnalyticsSummary {
  final double todayRevenue;
  final int todayOrders;
  final double weeklyRevenue;
  final int weeklyOrders;
  final double averageOrderValue;
  final List<DailySalesData> weeklySales;
  final List<TopSellingItem> topSellingItems;
  final Map<String, int> ordersByStatus;

  const BusinessAnalyticsSummary({
    required this.todayRevenue,
    required this.todayOrders,
    required this.weeklyRevenue,
    required this.weeklyOrders,
    required this.averageOrderValue,
    required this.weeklySales,
    required this.topSellingItems,
    required this.ordersByStatus,
  });

  factory BusinessAnalyticsSummary.empty() => const BusinessAnalyticsSummary(
        todayRevenue: 0.0,
        todayOrders: 0,
        weeklyRevenue: 0.0,
        weeklyOrders: 0,
        averageOrderValue: 0.0,
        weeklySales: [],
        topSellingItems: [],
        ordersByStatus: {},
      );
}
