
import 'package:finance_tracker_app/providers/report_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Raporlar'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Aylık'),
              Tab(text: 'Kategoriler'),
              Tab(text: 'Trend'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _MonthlyTab(),
            _CategoryTab(),
            _TrendTab(),
          ],
        ),
      ),
    );
  }
}

// AYLIK ÖZET
class _MonthlyTab extends ConsumerWidget {
  const _MonthlyTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final reportAsync = ref.watch(
        monthlyReportProvider((now.year, now.month)));

    return reportAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Hata: $e')),
      data: (report) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Özet kartlar
            Row(
              children: [
                _SummaryCard(
                  title: 'Gelir',
                  amount: report.totalIncome,
                  color: Colors.green,
                ),
                const SizedBox(width: 12),
                _SummaryCard(
                  title: 'Gider',
                  amount: report.totalExpense,
                  color: Colors.red,
                ),
                const SizedBox(width: 12),
                _SummaryCard(
                  title: 'Net',
                  amount: report.netBalance,
                  color: report.netBalance >= 0 ? Colors.blue : Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Gelir / Gider',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: [report.totalIncome, report.totalExpense]
                          .reduce((a, b) => a > b ? a : b) *
                      1.2,
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [
                      BarChartRodData(
                        toY: report.totalIncome,
                        color: Colors.green,
                        width: 40,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ]),
                    BarChartGroupData(x: 1, barRods: [
                      BarChartRodData(
                        toY: report.totalExpense,
                        color: Colors.red,
                        width: 40,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ]),
                  ],
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Text(
                          value == 0 ? 'Gelir' : 'Gider',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 60,
                        getTitlesWidget: (value, meta) => Text(
                          '₺${value.toInt()}',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(title,
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              '₺${amount.toStringAsFixed(0)}',
              style: TextStyle(color: color, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

// KATEGORİ DAĞILIMI
class _CategoryTab extends ConsumerWidget {
  const _CategoryTab();

  static const List<Color> _colors = [
    Colors.blue, Colors.red, Colors.green,
    Colors.orange, Colors.purple, Colors.teal,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final startDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
    final endDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${DateTime(now.year, now.month + 1, 0).day}';

    final reportAsync =
        ref.watch(categoryReportProvider((startDate, endDate)));

    return reportAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Hata: $e')),
      data: (categories) => categories.isEmpty
          ? const Center(child: Text('Bu dönemde harcama yok.'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sections: categories.asMap().entries.map((entry) {
                          final i = entry.key;
                          final cat = entry.value;
                          return PieChartSectionData(
                            value: cat.totalAmount,
                            color: _colors[i % _colors.length],
                            title: '%${cat.percentage.toStringAsFixed(1)}',
                            radius: 80,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList(),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Legend
                  ...categories.asMap().entries.map((entry) {
                    final i = entry.key;
                    final cat = entry.value;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: _colors[i % _colors.length],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(cat.categoryName)),
                          Text(
                            '₺${cat.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}

// TREND
class _TrendTab extends ConsumerWidget {
  const _TrendTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendAsync = ref.watch(trendProvider(6));

    return trendAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Hata: $e')),
      data: (trend) => trend.isEmpty
          ? const Center(child: Text('Yeterli veri yok.'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Son 6 Ay Gelir / Gider Trendi',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: LineChart(
                      LineChartData(
                        lineBarsData: [
                          // Gelir çizgisi
                          LineChartBarData(
                            spots: trend.asMap().entries.map((e) =>
                                FlSpot(e.key.toDouble(),
                                    e.value.totalIncome)).toList(),
                            isCurved: true,
                            color: Colors.green,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                          ),
                          // Gider çizgisi
                          LineChartBarData(
                            spots: trend.asMap().entries.map((e) =>
                                FlSpot(e.key.toDouble(),
                                    e.value.totalExpense)).toList(),
                            isCurved: true,
                            color: Colors.red,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i >= trend.length) return const Text('');
                                return Text(
                                  '${trend[i].month}/${trend[i].year % 100}',
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 60,
                              getTitlesWidget: (value, meta) => Text(
                                '₺${value.toInt()}',
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: const FlGridData(show: true),
                        borderData: FlBorderData(show: true),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Legend
                  Row(
                    children: [
                      Container(width: 20, height: 3, color: Colors.green),
                      const SizedBox(width: 8),
                      const Text('Gelir'),
                      const SizedBox(width: 24),
                      Container(width: 20, height: 3, color: Colors.red),
                      const SizedBox(width: 8),
                      const Text('Gider'),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}