import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/stats_service.dart';

class SuperAdminDashboardStats extends StatefulWidget {
  final String? token;
  const SuperAdminDashboardStats({super.key, this.token});

  @override
  State<SuperAdminDashboardStats> createState() =>
      _SuperAdminDashboardStatsState();
}

class _SuperAdminDashboardStatsState extends State<SuperAdminDashboardStats> {
  final StatsService _statsService = StatsService();
  bool loading = true;

  // Stats data
  late Map<String, dynamic> dashboardStats;
  late Map<String, dynamic> ordersByLaundry;
  late Map<String, dynamic> orderStatusDistribution;
  late List<dynamic> recentTransactions;
  late Map<String, dynamic> revenueTrend;

  @override
  void initState() {
    super.initState();
    _loadAllStats();
  }

  Future<void> _loadAllStats() async {
    try {
      final stats = await _statsService.getDashboardStats(token: widget.token);
      final orders = await _statsService.getOrdersByLaundry(
        token: widget.token,
      );
      final status = await _statsService.getOrderStatusDistribution(
        token: widget.token,
      );
      final transactions = await _statsService.getRecentTransactions(
        token: widget.token,
      );
      final revenue = await _statsService.getRevenueTrend(token: widget.token);

      setState(() {
        dashboardStats = stats;
        ordersByLaundry = orders;
        orderStatusDistribution = status;
        recentTransactions = transactions;
        revenueTrend = revenue;
        loading = false;
      });
    } catch (e) {
      print("Error loading stats: $e");
      setState(() => loading = false);
    }
  }

  List<BarChartGroupData> _getBarChartData() {
    List<BarChartGroupData> barGroups = [];
    final laundries = ordersByLaundry['laundries'] as List<dynamic>;

    for (int i = 0; i < laundries.length; i++) {
      final laundry = laundries[i] as Map<String, dynamic>;
      final count = (laundry['total_orders'] as num).toDouble();
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: count,
              color: Colors.indigo.shade400,
              width: 16,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
          ],
        ),
      );
    }
    return barGroups;
  }

  List<PieChartSectionData> _getPieChartData() {
    final statusList =
        orderStatusDistribution['statusDistribution'] as List<dynamic>;
    final colors = [
      Colors.green.shade500,
      Colors.blue.shade500,
      Colors.red.shade500,
    ];

    return statusList.asMap().entries.map((entry) {
      final index = entry.key;
      final status = entry.value as Map<String, dynamic>;
      final count = (status['count'] as num).toInt();
      final total = statusList.fold<int>(
        0,
        (sum, item) => sum + (item['count'] as num).toInt(),
      );
      final percent = ((count / total) * 100).toStringAsFixed(1);

      return PieChartSectionData(
        value: count.toDouble(),
        color: colors[index % colors.length],
        title: '$percent%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<FlSpot> _getLineChartSpots() {
    final trend = revenueTrend['revenueTrend'] as List<dynamic>;
    return List.generate(trend.length, (index) {
      final item = trend[index] as Map<String, dynamic>;
      final revenue = (item['revenue'] as num).toDouble();
      return FlSpot(index.toDouble(), revenue / 100000); // Divide for scaling
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return Colors.green;
      case 'diproses':
        return Colors.blue;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard Statistik')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Statistik'),
        elevation: 0,
        backgroundColor: Colors.indigo.shade600,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Pelanggan',
                    dashboardStats['totalUsers']?.toString() ?? '0',
                    Icons.people,
                    Colors.blue.shade400,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Total Laundry',
                    dashboardStats['totalLaundries']?.toString() ?? '0',
                    Icons.local_laundry_service,
                    Colors.green.shade400,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Pesanan',
                    dashboardStats['totalOrders']?.toString() ?? '0',
                    Icons.receipt,
                    Colors.orange.shade400,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Total Pendapatan',
                    'Rp ${((dashboardStats['totalRevenue'] ?? 0) / 1000000).toStringAsFixed(1)}M',
                    Icons.trending_up,
                    Colors.purple.shade400,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Bar Chart - Orders by Laundry
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jumlah Pesanan per Laundry',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 250,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 50,
                          barGroups: _getBarChartData(),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final laundries =
                                      ordersByLaundry['laundries']
                                          as List<dynamic>;
                                  if (value.toInt() < laundries.length) {
                                    final laundry =
                                        laundries[value.toInt()]
                                            as Map<String, dynamic>;
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        (laundry['nama_laundry'] as String)
                                            .substring(0, 3),
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: const TextStyle(fontSize: 10),
                                  );
                                },
                              ),
                            ),
                          ),
                          gridData: const FlGridData(
                            show: true,
                            drawVerticalLine: false,
                          ),
                          borderData: FlBorderData(show: false),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Row: Pie Chart + Status Distribution
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Status Pesanan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 200,
                            child: PieChart(
                              PieChartData(
                                sections: _getPieChartData(),
                                centerSpaceRadius: 30,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Distribusi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...(orderStatusDistribution['statusDistribution']
                                  as List<dynamic>)
                              .map((item) {
                                final status = item as Map<String, dynamic>;
                                final count = status['count'] as int;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _getStatusColor(
                                            status['status'],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          status['status'],
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                      Text(
                                        count.toString(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              })
                              .toList(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Line Chart - Revenue Trend
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tren Pendapatan (7 Hari Terakhir)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 250,
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: true),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final trend =
                                      revenueTrend['revenueTrend']
                                          as List<dynamic>;
                                  if (value.toInt() < trend.length) {
                                    final item =
                                        trend[value.toInt()]
                                            as Map<String, dynamic>;
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        (item['date'] as String).substring(
                                          0,
                                          5,
                                        ),
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    '${value.toInt()}M',
                                    style: const TextStyle(fontSize: 10),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _getLineChartSpots(),
                              isCurved: true,
                              color: Colors.indigo.shade500,
                              barWidth: 3,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Colors.indigo.shade200.withOpacity(0.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Recent Transactions
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Transaksi Terbaru',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...recentTransactions.map((transaction) {
                      final trans = transaction as Map<String, dynamic>;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.indigo.shade100,
                              ),
                              child: Icon(
                                Icons.receipt_long,
                                color: Colors.indigo.shade600,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trans['customer'] ?? 'Unknown',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    trans['laundry'] ?? 'Laundry',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Rp ${((trans['amount'] ?? 0) / 1000).toStringAsFixed(0)}K',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(
                                      trans['status'],
                                    ).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    trans['status'] ?? 'pending',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: _getStatusColor(trans['status']),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
