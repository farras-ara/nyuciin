import 'package:flutter/material.dart';
import '../../services/pesanan_service.dart';

class AdminLaporanPendapatan extends StatefulWidget {
  const AdminLaporanPendapatan({super.key});

  @override
  State<AdminLaporanPendapatan> createState() => _AdminLaporanPendapatanState();
}

class _AdminLaporanPendapatanState extends State<AdminLaporanPendapatan> {
  final PesananService _service = PesananService();
  List<dynamic> pesanan = [];
  bool loading = true;
  String selectedFilter = 'semua'; // semua, selesai, pending

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final list = await _service.getAllOrders();
      setState(() => pesanan = list);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  int _getTotalRevenue() {
    return pesanan.fold<int>(
      0,
      (sum, p) => sum + (int.tryParse((p['total_harga'] ?? 0).toString()) ?? 0),
    );
  }

  int _getCompletedRevenue() {
    return pesanan
        .where(
          (p) => (p['status']?.toString().toLowerCase() ?? '') == 'selesai',
        )
        .fold<int>(
          0,
          (sum, p) =>
              sum + (int.tryParse((p['total_harga'] ?? 0).toString()) ?? 0),
        );
  }

  int _getPendingRevenue() {
    return pesanan
        .where(
          (p) => (p['status']?.toString().toLowerCase() ?? '') != 'selesai',
        )
        .fold<int>(
          0,
          (sum, p) =>
              sum + (int.tryParse((p['total_harga'] ?? 0).toString()) ?? 0),
        );
  }

  List<dynamic> _getFilteredPesanan() {
    if (selectedFilter == 'selesai') {
      return pesanan
          .where(
            (p) => (p['status']?.toString().toLowerCase() ?? '') == 'selesai',
          )
          .toList();
    } else if (selectedFilter == 'pending') {
      return pesanan
          .where(
            (p) => (p['status']?.toString().toLowerCase() ?? '') != 'selesai',
          )
          .toList();
    }
    return pesanan;
  }

  Map<String, int> _getRevenueByLaundry() {
    final map = <String, int>{};
    for (var p in pesanan) {
      final laundry = (p['nama_laundry'] ?? p['laundry_name'] ?? 'Unknown')
          .toString();
      final revenue = int.tryParse((p['total_harga'] ?? 0).toString()) ?? 0;
      map[laundry] = (map[laundry] ?? 0) + revenue;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final total = _getTotalRevenue();
    final completed = _getCompletedRevenue();
    final pending = _getPendingRevenue();
    final filtered = _getFilteredPesanan();
    final byLaundry = _getRevenueByLaundry();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Pendapatan'),
        elevation: 0,
        backgroundColor: Colors.blue.shade700,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stats cards
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Total Pendapatan',
                              'Rp${total.toString()}',
                              Colors.blue,
                              Icons.trending_up,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Terverifikasi',
                              'Rp${completed.toString()}',
                              Colors.green,
                              Icons.check_circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Tertunda',
                              'Rp${pending.toString()}',
                              Colors.orange,
                              Icons.schedule,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Jumlah Pesanan',
                              pesanan.length.toString(),
                              Colors.purple,
                              Icons.shopping_cart,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Filter buttons
                      Row(
                        children: [
                          Expanded(child: _buildFilterButton('Semua', 'semua')),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildFilterButton('Selesai', 'selesai'),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildFilterButton('Pending', 'pending'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Revenue by laundry section
                      const Text(
                        'Pendapatan per Cabang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (byLaundry.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.store,
                                  size: 48,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Belum ada data',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: byLaundry.entries
                                .map(
                                  (entry) => Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                entry.key,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          'Rp${entry.value}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Filtered orders list
                      const Text(
                        'Daftar Pesanan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (filtered.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.receipt_long,
                                  size: 48,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Belum ada pesanan',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final p = filtered[i];
                            final status = p['status']?.toString() ?? '-';
                            final total =
                                int.tryParse(
                                  (p['total_harga'] ?? 0).toString(),
                                ) ??
                                0;
                            return _buildOrderItemCard(p, status, total);
                          },
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildOrderItemCard(Map<String, dynamic> p, String status, int total) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.grey.shade50, Colors.grey.shade100],
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          title: Text(
            'Pesanan #${p['id'] ?? '-'} - ${p['nama'] ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${p['tanggal_pesan'] ?? '-'} • Rp${total.toString()}',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getStatusColor(status).withOpacity(0.2),
              border: Border.all(color: _getStatusColor(status)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: _getStatusColor(status),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withOpacity(0.1), color.withOpacity(0.2)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterButton(String label, String filter) {
    final isActive = selectedFilter == filter;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Colors.blue.shade700 : Colors.grey.shade200,
        foregroundColor: isActive ? Colors.white : Colors.black87,
        elevation: isActive ? 4 : 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () => setState(() => selectedFilter = filter),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'diproses':
        return Colors.blue;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
