import 'package:flutter/material.dart';

class KaryawanDashboard extends StatefulWidget {
  const KaryawanDashboard({super.key});

  @override
  State<KaryawanDashboard> createState() => _KaryawanDashboardState();
}

class _KaryawanDashboardState extends State<KaryawanDashboard> {
  List<Map<String, dynamic>> tasks = [
    {
      'id': 123,
      'customer': 'Budi Santoso',
      'task': 'Jemput cucian',
      'time': '09:00',
      'status': 'baru', // baru, diterima, diproses, selesai
    },
    {
      'id': 124,
      'customer': 'Siti Aminah',
      'task': 'Antar cucian',
      'time': '10:30',
      'status': 'diterima',
    },
  ];

  int newOrderNotifications = 0;

  void _acceptOrder(int id) {
    setState(() {
      final i = tasks.indexWhere((t) => t['id'] == id);
      if (i != -1) tasks[i]['status'] = 'diterima';
    });
  }

  void _processOrder(int id) {
    setState(() {
      final i = tasks.indexWhere((t) => t['id'] == id);
      if (i != -1) tasks[i]['status'] = 'diproses';
    });
  }

  void _completeOrder(int id) {
    setState(() {
      final i = tasks.indexWhere((t) => t['id'] == id);
      if (i != -1) tasks[i]['status'] = 'selesai';
    });
  }

  void _reportToAdmin(int id) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Laporkan Hasil Kerja ke Admin'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Masukkan laporan singkat...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    if (ok == true) {
      // Simulate sending report
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Laporan terkirim: ${controller.text}')),
      );
    }
  }

  void _simulateNewOrder() {
    setState(() {
      final newId =
          (tasks.isNotEmpty
              ? tasks.map((t) => t['id'] as int).reduce((a, b) => a > b ? a : b)
              : 124) +
          1;
      tasks.insert(0, {
        'id': newId,
        'customer': 'Pelanggan Baru',
        'task': 'Jemput cucian',
        'time': 'Now',
        'status': 'baru',
      });
      newOrderNotifications += 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pesanan baru masuk (simulasi)')),
    );
  }

  void _clearNotifications() {
    setState(() => newOrderNotifications = 0);
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true)
      Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'baru':
        return Colors.orange;
      case 'diterima':
        return Colors.blue;
      case 'diproses':
        return Colors.teal;
      case 'selesai':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayTasks = tasks.length;
    final inProgress = tasks
        .where((t) => t['status'] == 'diproses' || t['status'] == 'diterima')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Karyawan - Tugas Hari Ini'),
        actions: [
          IconButton(
            onPressed: _simulateNewOrder,
            icon: const Icon(Icons.add_alert_outlined),
            tooltip: 'Simulasi Pesanan Baru',
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  _clearNotifications();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notifikasi dibersihkan')),
                  );
                },
                icon: const Icon(Icons.notifications_none),
                tooltip: 'Notifikasi',
              ),
              if (newOrderNotifications > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      newOrderNotifications.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(onPressed: _confirmLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // simulate refresh
          await Future.delayed(const Duration(milliseconds: 500));
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Data diperbarui')));
        },
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Halo, Karyawan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Lihat tugas Anda hari ini dan kelola pesanan dengan cepat.',
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$todayTasks tugas',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$inProgress sedang diproses',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Task list
            ...tasks.map((t) {
              final status = t['status'] as String;
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _statusColor(status).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.local_laundry_service,
                              color: _statusColor(status),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pesanan #${t['id']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${t['customer']} • ${t['task']} • ${t['time']}',
                                  style: const TextStyle(color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _statusColor(status).withOpacity(0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: _statusColor(status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (status == 'baru')
                            ElevatedButton.icon(
                              onPressed: () => _acceptOrder(t['id'] as int),
                              icon: const Icon(Icons.check),
                              label: const Text('Terima'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                              ),
                            ),
                          if (status == 'diterima')
                            ElevatedButton.icon(
                              onPressed: () => _processOrder(t['id'] as int),
                              icon: const Icon(Icons.engineering),
                              label: const Text('Proses'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                              ),
                            ),
                          if (status == 'diproses')
                            ElevatedButton.icon(
                              onPressed: () => _completeOrder(t['id'] as int),
                              icon: const Icon(Icons.done_all),
                              label: const Text('Selesai'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => _reportToAdmin(t['id'] as int),
                            child: const Text('Laporkan'),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                tasks.removeWhere((x) => x['id'] == t['id']);
                              });
                            },
                            child: const Text('Hapus'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
