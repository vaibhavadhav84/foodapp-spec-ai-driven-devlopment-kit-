import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../domain/models/analytics_model.dart';
import '../../orders/domain/models/order_model.dart';

import '../../../core/mock/mock_data.dart';

class AnalyticsRepository {
  final FirebaseFirestore _firestore;

  AnalyticsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<BusinessAnalyticsSummary> watchAnalytics(String businessId) {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));

    return _firestore
        .collection(FirebaseCollections.orders)
        .where('businessId', isEqualTo: businessId)
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(sevenDaysAgo))
        .snapshots()
        .map((snapshot) {
      final orders =
          snapshot.docs.map((d) => OrderModel.fromFirestore(d)).toList();

      if (orders.isEmpty) {
        return MockData.analyticsSummary;
      }

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);

      double todayRevenue = 0.0;
      int todayOrders = 0;
      double weeklyRevenue = 0.0;
      int weeklyOrders = 0;

      final Map<String, int> ordersByStatus = {};
      final Map<String, _ItemStats> itemStatsMap = {};
      final Map<String, _DayStats> dayStatsMap = {};

      // Initialize last 7 days keys
      for (int i = 6; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        final dayLabel = DateFormat('E').format(date); // Mon, Tue, etc.
        dayStatsMap[dayLabel] = _DayStats(revenue: 0, orderCount: 0);
      }

      for (final order in orders) {
        // Status breakdown
        ordersByStatus[order.orderStatus.value] =
            (ordersByStatus[order.orderStatus.value] ?? 0) + 1;

        final isPaidOrCompleted =
            order.orderStatus == OrderStatus.completed ||
            order.paymentStatus == PaymentStatus.paid;

        if (isPaidOrCompleted) {
          weeklyRevenue += order.total;
          weeklyOrders++;

          final dayLabel = DateFormat('E').format(order.createdAt);
          if (dayStatsMap.containsKey(dayLabel)) {
            final existing = dayStatsMap[dayLabel]!;
            dayStatsMap[dayLabel] = _DayStats(
              revenue: existing.revenue + order.total,
              orderCount: existing.orderCount + 1,
            );
          }

          if (order.createdAt.isAfter(todayStart)) {
            todayRevenue += order.total;
            todayOrders++;
          }

          // Item sales
          for (final item in order.items) {
            final key = item.productId;
            if (itemStatsMap.containsKey(key)) {
              final s = itemStatsMap[key]!;
              itemStatsMap[key] = _ItemStats(
                name: item.name,
                qty: s.qty + item.quantity,
                revenue: s.revenue + item.itemTotal,
              );
            } else {
              itemStatsMap[key] = _ItemStats(
                name: item.name,
                qty: item.quantity,
                revenue: item.itemTotal,
              );
            }
          }
        }
      }

      final weeklySales = dayStatsMap.entries
          .map((e) => DailySalesData(
                dayLabel: e.key,
                revenue: e.value.revenue,
                orderCount: e.value.orderCount,
              ))
          .toList();

      final topSellingItems = itemStatsMap.entries
          .map((e) => TopSellingItem(
                productId: e.key,
                name: e.value.name,
                quantitySold: e.value.qty,
                totalRevenue: e.value.revenue,
              ))
          .toList()
        ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

      final averageOrderValue =
          weeklyOrders > 0 ? weeklyRevenue / weeklyOrders : 0.0;

      return BusinessAnalyticsSummary(
        todayRevenue: todayRevenue,
        todayOrders: todayOrders,
        weeklyRevenue: weeklyRevenue,
        weeklyOrders: weeklyOrders,
        averageOrderValue: averageOrderValue,
        weeklySales: weeklySales,
        topSellingItems: topSellingItems.take(5).toList(),
        ordersByStatus: ordersByStatus,
      );
    });
  }
}

class _ItemStats {
  final String name;
  final int qty;
  final double revenue;
  _ItemStats({required this.name, required this.qty, required this.revenue});
}

class _DayStats {
  final double revenue;
  final int orderCount;
  _DayStats({required this.revenue, required this.orderCount});
}
