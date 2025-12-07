import 'package:flutter/material.dart';

class SuperAdminVerifikasiPage extends StatelessWidget {
  const SuperAdminVerifikasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Laundry Baru')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Verifikasi Laundry',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tinjau permintaan pendaftaran laundry baru dan verifikasi identitas/berkas.',
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Center(
                child: Text(
                  'Daftar pendaftaran baru akan tampil di sini',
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
