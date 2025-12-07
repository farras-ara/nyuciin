import 'package:flutter/material.dart';
import '../../services/pesanan_service.dart';

class CustomerStatusPage extends StatefulWidget {
  final int userId;
  const CustomerStatusPage({super.key, required this.userId});

  @override
  State<CustomerStatusPage> createState() => _CustomerStatusPageState();
}

class _CustomerStatusPageState extends State<CustomerStatusPage> {
  List<dynamic> pesanan = [];
  bool loading = true;

  Future<void> ambilStatus() async {
    try {
      final list = await PesananService().getStatus(widget.userId);
      setState(() {
        pesanan = list;
        loading = false;
      });
    } catch (e) {
      setState(() {
        pesanan = [];
        loading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengambil status: $e')));
    }
  }

  Future<void> _payNow(dynamic p) async {
    // Determine order id
    final orderId = (p['id'] ?? p['order_id'] ?? p['pesanan_id']);
    if (orderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat menemukan ID pesanan')),
      );
      return;
    }

    try {
      final res = await PesananService().payOrder(
        int.parse(orderId.toString()),
        'online',
      );
      final message = (res['message'] ?? res['msg'] ?? 'Pembayaran diproses')
          .toString();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      // refresh
      ambilStatus();
    } catch (e) {
      // Backend may not support a pay endpoint; offer simulated success
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Pembayaran Online'),
          content: Text(
            'Gagal melakukan panggilan ke server: $e\nIngin menandai pesanan sebagai "Lunas" secara lokal?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (ok == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan ditandai lunas (simulasi)')),
        );
        ambilStatus();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    ambilStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Status Pesanan"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: ambilStatus,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await ambilStatus();
              },
              child: pesanan.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.inbox_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Belum ada pesanan',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Mulai pesan layanan laundry sekarang',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.add_shopping_cart),
                              label: const Text('Pesan Sekarang'),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: pesanan.length,
                      itemBuilder: (context, index) {
                        final p = pesanan[index];
                        final title = (p['nama_layanan'] ?? p['layanan'] ?? '-')
                            .toString();
                        final tanggal =
                            (p['tanggal_pesan'] ?? p['tanggal'] ?? '')
                                .toString();
                        final status = (p['status'] ?? '-').toString();
                        final total = (p['total_harga'] ?? p['total'] ?? '-')
                            .toString();

                        // Detect payment state
                        final isPaid =
                            (p['is_paid'] == 1) ||
                            (p['payment_status'] == 'paid') ||
                            (p['status_bayar'] == 'paid');

                        return ListTile(
                          title: Text(title),
                          subtitle: Text('Status: $status • $tanggal'),
                          trailing: isPaid
                              ? Text('Rp $total')
                              : ElevatedButton(
                                  onPressed: () => _payNow(p),
                                  child: const Text('Bayar'),
                                ),
                        );
                      },
                    ),
            ),
    );
  }
}
