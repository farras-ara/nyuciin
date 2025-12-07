import 'package:flutter/material.dart';
import '../../services/layanan_service.dart';

class AdminLaundryDetail extends StatefulWidget {
  final Map<String, dynamic> laundry;
  const AdminLaundryDetail({super.key, required this.laundry});

  @override
  State<AdminLaundryDetail> createState() => _AdminLaundryDetailState();
}

class _AdminLaundryDetailState extends State<AdminLaundryDetail> {
  final LayananService _layananService = LayananService();
  List<dynamic> layanan = [];
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _loadLayanan();
  }

  Future<void> _loadLayanan() async {
    setState(() => loading = true);
    try {
      final list = await _layananService.getLayananByLaundry(
        widget.laundry['id'] ?? widget.laundry['laundry_id'] ?? 0,
      );
      setState(() => layanan = list);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat layanan: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  void _showEditLayanan([Map<String, dynamic>? item]) {
    final nameC = TextEditingController(
      text: item?['nama_layanan'] ?? item?['name'] ?? '',
    );
    final priceC = TextEditingController(
      text: (item?['harga'] ?? '').toString(),
    );
    final descC = TextEditingController(text: item?['deskripsi'] ?? '');

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item == null ? 'Tambah Layanan' : 'Edit Layanan',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 24),
                _buildTextField(
                  nameC,
                  'Nama Layanan',
                  Icons.local_laundry_service,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  priceC,
                  'Harga (Rp)',
                  Icons.attach_money,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  descC,
                  'Deskripsi',
                  Icons.description,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final newItem = {
                          'nama_layanan': nameC.text,
                          'harga': int.tryParse(priceC.text) ?? 0,
                          'deskripsi': descC.text,
                        };
                        Navigator.pop(context);
                        if (item == null) {
                          final res = await _layananService.createLayanan(
                            widget.laundry['id'],
                            newItem,
                          );
                          if (res['status'] == true) {
                            setState(() => layanan.insert(0, newItem));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Layanan dibuat (lokal)'),
                              ),
                            );
                          }
                        } else {
                          final res = await _layananService.updateLayanan(
                            item['id'],
                            newItem,
                          );
                          if (res['status'] == true) {
                            final idx = layanan.indexWhere(
                              (e) =>
                                  (e['id'] ?? e['nama_layanan']) ==
                                  (item['id'] ?? item['nama_layanan']),
                            );
                            if (idx >= 0)
                              setState(
                                () => layanan[idx] = {...item, ...newItem},
                              );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Layanan diperbarui (lokal)'),
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Simpan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue.shade700),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final laundry = widget.laundry;
    return Scaffold(
      appBar: AppBar(
        title: Text(laundry['nama_laundry'] ?? laundry['name'] ?? 'Cabang'),
        elevation: 0,
        backgroundColor: Colors.blue.shade700,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.blue.shade50, Colors.blue.shade100],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade400,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.info,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Informasi Cabang',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    laundry['alamat'] ?? '-',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoTile(
                                Icons.access_time,
                                'Jam Operasional',
                                '${laundry['jam_buka'] ?? '-'} - ${laundry['jam_tutup'] ?? '-'}',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildInfoTile(
                                Icons.phone,
                                'Telepon',
                                laundry['nomor_telp'] ?? '-',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Layanan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showEditLayanan(),
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                layanan.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.local_laundry_service,
                                size: 48,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Belum ada layanan',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: layanan.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final item = layanan[i];
                          return Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.orange.shade50,
                                    Colors.orange.shade100,
                                  ],
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade400,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.local_laundry_service,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  item['nama_layanan'] ??
                                      item['name'] ??
                                      'Layanan',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                subtitle: Text(
                                  'Rp${item['harga'] ?? 0} • ${item['deskripsi'] ?? ''}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  color: Colors.blue.shade700,
                                  onPressed: () => _showEditLayanan(item),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saving ? null : _saveToServer,
                    icon: saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.cloud_upload),
                    label: Text(
                      saving ? 'Menyimpan...' : 'Simpan Perubahan ke Server',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _saveToServer() async {
    if (saving) return;
    setState(() => saving = true);
    final laundryId = widget.laundry['id'] ?? widget.laundry['laundry_id'] ?? 0;
    int success = 0;
    int failed = 0;

    for (var item in List<Map<String, dynamic>>.from(layanan)) {
      try {
        if (item['id'] == null) {
          final res = await _layananService.createLayanan(laundryId, item);
          if (res['status'] == true) {
            success++;
            // if backend returns created id, merge it
            if (res['data'] is Map && res['data']['id'] != null) {
              item['id'] = res['data']['id'];
            }
          } else {
            failed++;
          }
        } else {
          final res = await _layananService.updateLayanan(item['id'], item);
          if (res['status'] == true) {
            success++;
          } else {
            failed++;
          }
        }
      } catch (e) {
        failed++;
      }
    }

    if (!mounted) return;
    setState(() => saving = false);

    if (success > 0 && failed == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil menyimpan $success item ke server')),
      );
    } else if (success > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tersimpan $success, gagal $failed')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan ke server')),
      );
    }
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.blue.shade700),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
