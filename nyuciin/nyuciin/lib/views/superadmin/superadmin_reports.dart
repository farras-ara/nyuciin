import 'package:flutter/material.dart';

class SuperAdminReports extends StatelessWidget {
  const SuperAdminReports({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Laporan')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Laporan & Export',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Buat laporan transaksi, pendapatan, atau export CSV/PDF.',
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Generate Laporan (placeholder)'),
                  ),
                );
              },
              icon: const Icon(Icons.file_download),
              label: const Text('Generate Laporan'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: Text(
                  'Riwayat laporan akan tampil di sini',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
