import 'package:flutter/material.dart';

class SuperAdminFinance extends StatelessWidget {
  const SuperAdminFinance({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Keuangan')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Keuangan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Lihat pendapatan, biaya, dan laporan keuangan.'),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Lihat Detail Keuangan (placeholder)'),
                ),
              ),
              icon: const Icon(Icons.pie_chart),
              label: const Text('Lihat Laporan Keuangan'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: Text(
                  'Data keuangan akan tampil di sini',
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
