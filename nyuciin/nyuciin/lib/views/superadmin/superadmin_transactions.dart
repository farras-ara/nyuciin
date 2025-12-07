import 'package:flutter/material.dart';

class SuperAdminTransactions extends StatelessWidget {
  const SuperAdminTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Transaksi')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat Transaksi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Cari, filter, dan ekspor transaksi.'),
            const SizedBox(height: 18),
            Expanded(
              child: Center(
                child: Text(
                  'Daftar transaksi akan tampil di sini',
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
