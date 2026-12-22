import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../controllers/analytics_controller.dart';
import '../../domain/models/analytics_model.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AnalyticsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales & Performance'),
      ),
      body: Obx(() {
        final summary = controller.summary.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: '7-Day Revenue',
                      value: '₹${summary.weeklyRevenue.toStringAsFixed(0)}',
                      subtitle: '${summary.weeklyOrders} orders',
                      icon: Icons.trending_up_rounded,
                      iconColor: AppColors.primary,
                      iconBgColor: AppColors.primarySurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Avg Order Value',
                      value: '₹${summary.averageOrderValue.toStringAsFixed(0)}',
                      subtitle: 'per order',
                      icon: Icons.receipt_outlined,
                      iconColor: Colors.teal,
                      iconBgColor: Colors.teal.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Bar Chart: Daily Revenue
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily Revenue (Past 7 Days)', style: AppTextStyles.titleLarge),
                    const SizedBox(height: 4),
                    Text('Earnings across the week in ₹', style: AppTextStyles.bodySmall),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 180,
                      child: summary.weeklySales.isEmpty
                          ? const Center(child: Text('No sales data recorded yet'))
                          : BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: _calculateMaxY(summary.weeklySales),
                                barTouchData: BarTouchData(
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipColor: (_) => AppColors.primary,
                                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                      return BarTooltipItem(
                                        '₹${rod.toY.toInt()}',
                                        const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (val, meta) {
                                        final index = val.toInt();
                                        if (index >= 0 &&
                                            index < summary.weeklySales.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 6),
                                            child: Text(
                                              summary.weeklySales[index].dayLabel,
                                              style: AppTextStyles.bodySmall,
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ),
                                  leftTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                barGroups: List.generate(
                                  summary.weeklySales.length,
                                  (index) => BarChartGroupData(
                                    x: index,
                                    barRods: [
                                      BarChartRodData(
                                        toY: summary.weeklySales[index].revenue,
                                        color: AppColors.primary,
                                        width: 16,
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Top Selling Dishes
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Top Selling Dishes', style: AppTextStyles.titleLarge),
                    const SizedBox(height: 4),
                    Text('Highest demand menu items', style: AppTextStyles.bodySmall),
                    const SizedBox(height: 16),
                    if (summary.topSellingItems.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: Text('No item sales recorded yet')),
                      )
                    else
                      ...summary.topSellingItems.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySurface,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(Icons.star_rounded,
                                      color: AppColors.primary, size: 20),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name,
                                        style: AppTextStyles.titleMedium),
                                    Text(
                                      '${item.quantitySold} units sold',
                                      style: AppTextStyles.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${item.totalRevenue.toStringAsFixed(0)}',
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  double _calculateMaxY(List<DailySalesData> sales) {
    if (sales.isEmpty) return 1000;
    double max = 0;
    for (var s in sales) {
      if (s.revenue > max) max = s.revenue;
    }
    return max > 0 ? max * 1.2 : 1000;
  }
}
