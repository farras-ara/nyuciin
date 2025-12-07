import 'package:flutter/material.dart';

class SuperAdminSettings extends StatelessWidget {
  const SuperAdminSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Sistem')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'Pengaturan Sistem',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: true,
              onChanged: (v) {},
              title: const Text('Maintenance Mode'),
              subtitle: const Text('Matikan akses publik sementara'),
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Manajemen Peran & Izin'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Backup & Restore Database'),
              onTap: () {},
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Simpan pengaturan (placeholder)'),
                ),
              ),
              icon: const Icon(Icons.save),
              label: const Text('Simpan Pengaturan'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
              ),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Konfirmasi Keluar'),
                    content: const Text(
                      'Anda yakin ingin keluar dari akun Super Admin?',
                    ),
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

                if (confirm == true) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
