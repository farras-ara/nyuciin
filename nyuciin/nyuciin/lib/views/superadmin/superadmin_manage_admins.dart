import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class SuperAdminManageAdmins extends StatefulWidget {
  final String? token;
  const SuperAdminManageAdmins({super.key, this.token});

  @override
  State<SuperAdminManageAdmins> createState() => _SuperAdminManageAdminsState();
}

class _SuperAdminManageAdminsState extends State<SuperAdminManageAdmins> {
  final AdminService _adminService = AdminService();
  List<Map<String, dynamic>> admins = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAdmins();
  }

  Future<void> _loadAdmins() async {
    setState(() => loading = true);
    final result = await _adminService.getAdmins(token: widget.token);
    setState(() {
      admins = result;
      loading = false;
    });
  }

  void _showCreateAdminDialog() {
    final emailController = TextEditingController();
    final namaController = TextEditingController();
    final passwordController = TextEditingController();
    final alamatController = TextEditingController();
    final noHpController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat Admin Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              TextField(
                controller: alamatController,
                decoration: const InputDecoration(
                  labelText: 'Alamat (opsional)',
                ),
              ),
              TextField(
                controller: noHpController,
                decoration: const InputDecoration(
                  labelText: 'No HP (opsional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _adminService.createAdmin(
                email: emailController.text,
                nama: namaController.text,
                password: passwordController.text,
                alamat: alamatController.text.isNotEmpty
                    ? alamatController.text
                    : null,
                noHp: noHpController.text.isNotEmpty
                    ? noHpController.text
                    : null,
                token: widget.token,
              );

              if (mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Admin berhasil dibuat!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadAdmins();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Gagal membuat admin'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  void _showEditAdminDialog(Map<String, dynamic> admin) {
    final emailController = TextEditingController(text: admin['email']);
    final namaController = TextEditingController(text: admin['nama']);
    final alamatController = TextEditingController(text: admin['alamat'] ?? '');
    final noHpController = TextEditingController(text: admin['no_hp'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Admin'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                enabled: false,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: alamatController,
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
              TextField(
                controller: noHpController,
                decoration: const InputDecoration(labelText: 'No HP'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _adminService.updateAdmin(
                id: admin['id'],
                email: emailController.text,
                nama: namaController.text,
                alamat: alamatController.text,
                noHp: noHpController.text,
                token: widget.token,
              );

              if (mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Admin berhasil diperbarui!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadAdmins();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Gagal memperbarui admin'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _deleteAdmin(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Admin'),
        content: const Text('Apakah Anda yakin ingin menghapus admin ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _adminService.deleteAdmin(
                id: id,
                token: widget.token,
              );

              if (mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Admin berhasil dihapus!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadAdmins();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Gagal menghapus admin'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Admin')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daftar Admin Laundry',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Dari sini Anda dapat membuat, mengedit, dan menghapus akun admin laundry.',
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _showCreateAdminDialog,
              icon: const Icon(Icons.person_add),
              label: const Text('Daftarkan Admin Baru'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : admins.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada admin terdaftar',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.builder(
                      itemCount: admins.length,
                      itemBuilder: (context, index) {
                        final admin = admins[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(admin['nama'][0].toUpperCase()),
                            ),
                            title: Text(admin['nama']),
                            subtitle: Text(admin['email']),
                            trailing: PopupMenuButton(
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  onTap: () => _showEditAdminDialog(admin),
                                  child: const Text('Edit'),
                                ),
                                PopupMenuItem(
                                  onTap: () => _deleteAdmin(admin['id']),
                                  child: const Text(
                                    'Hapus',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
