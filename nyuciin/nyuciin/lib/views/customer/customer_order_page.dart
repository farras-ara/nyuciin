import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/pesanan_service.dart';
import '../../services/laundry_service.dart';
import '../../config/api.dart';
import 'customer_status_page.dart';

class CustomerOrderPage extends StatefulWidget {
  final int userId;
  final int? initialLaundryId;
  const CustomerOrderPage({
    super.key,
    required this.userId,
    this.initialLaundryId,
  });

  @override
  State<CustomerOrderPage> createState() => _CustomerOrderPageState();
}

class _CustomerOrderPageState extends State<CustomerOrderPage> {
  final jumlahC = TextEditingController();
  bool loading = false;
  bool loadingData = true;
  bool loadingLayanan = false;
  String paymentMethod = 'offline';

  List<dynamic> laundryList = [];
  List<dynamic> layananList = [];

  dynamic selectedLaundry;
  dynamic selectedLayanan;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final laundry = await LaundryService().getLaundryList();
      setState(() {
        laundryList = laundry;
        // Pre-select laundry if initialLaundryId provided
        if (widget.initialLaundryId != null) {
          selectedLaundry = laundryList.firstWhere(
            (l) => l['id'] == widget.initialLaundryId,
            orElse: () => null,
          );
          // Load layanan for pre-selected laundry
          if (selectedLaundry != null) {
            // pass the whole laundry object so _loadLayanan can
            // use embedded layanan if provided by the API
            _loadLayanan(selectedLaundry);
          } else {
            loadingData = false;
          }
        } else {
          loadingData = false;
        }
      });
    } catch (e) {
      debugPrint('Error loading laundry: $e');
      setState(() => loadingData = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data laundry: $e')),
        );
      }
    }
  }

  Future<void> _loadLayanan(dynamic laundryId) async {
    setState(() => loadingLayanan = true);
    try {
      // If the selected laundry object already contains layanan data, use it
      if (laundryId is Map && laundryId['layanan'] is List) {
        setState(() {
          layananList = List<dynamic>.from(laundryId['layanan']);
          selectedLayanan = null;
          loadingLayanan = false;
        });
        return;
      }
      // Fetch layanan for selected laundry from backend
      final laundryIdVal = laundryId is int
          ? laundryId
          : int.tryParse(laundryId.toString());
      // ApiConfig.getLayanan already contains '?route=layanan', so append
      // additional params using '&'
      final uri = Uri.parse('${ApiConfig.getLayanan}&laundry_id=$laundryIdVal');

      debugPrint('Fetching layanan from: $uri');

      final res = await http.get(uri);
      final data = jsonDecode(res.body);

      debugPrint('Layanan response: $data');

      if (data['status'] == true) {
        setState(() {
          layananList = data['data'] ?? [];
          selectedLayanan = null; // Reset selection
          loadingData = false;
          loadingLayanan = false;
        });
      } else {
        debugPrint('Failed to load layanan: ${data['message']}');
        setState(() {
          layananList = [];
          selectedLayanan = null;
          loadingData = false;
          loadingLayanan = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading layanan: $e');
      setState(() {
        layananList = [];
        selectedLayanan = null;
        loadingData = false;
        loadingLayanan = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat layanan: $e')));
      }
    }
  }

  Future<void> kirimPesanan() async {
    // Validate inputs
    if (selectedLaundry == null ||
        selectedLayanan == null ||
        jumlahC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi semua kolom terlebih dahulu')),
      );
      return;
    }

    final jumlah = int.tryParse(jumlahC.text);
    if (jumlah == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus berupa angka valid')),
      );
      return;
    }

    // Safe type conversion with fallback to string IDs if needed
    dynamic rawLaundryId = selectedLaundry['id'];
    dynamic rawLayananId = selectedLayanan['id'];

    debugPrint(
      'DEBUG: rawLaundryId type=${rawLaundryId.runtimeType}, value=$rawLaundryId',
    );
    debugPrint(
      'DEBUG: rawLayananId type=${rawLayananId.runtimeType}, value=$rawLayananId',
    );

    // Convert to int if possible, or keep as string/dynamic if backend expects it
    int? laundryId;
    int? layananId;

    if (rawLaundryId is int) {
      laundryId = rawLaundryId;
    } else if (rawLaundryId is String) {
      laundryId = int.tryParse(rawLaundryId);
    } else {
      laundryId = int.tryParse(rawLaundryId.toString());
    }

    if (rawLayananId is int) {
      layananId = rawLayananId;
    } else if (rawLayananId is String) {
      layananId = int.tryParse(rawLayananId);
    } else {
      layananId = int.tryParse(rawLayananId.toString());
    }

    debugPrint(
      'DEBUG: After conversion - laundryId=$laundryId, layananId=$layananId',
    );

    if (laundryId == null || layananId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ID laundry/layanan tidak valid. Coba pilih ulang.'),
          ),
        );
      }
      return;
    }

    setState(() => loading = true);
    try {
      debugPrint(
        'DEBUG: kirimPesanan - userId=${widget.userId}, laundryId=$laundryId, layananId=$layananId, jumlah=$jumlah',
      );
      final res = await PesananService().createOrder(
        userId: widget.userId,
        laundryId: laundryId,
        layananId: layananId,
        jumlah: jumlah,
        paymentMethod: paymentMethod,
      );

      if (!mounted) return;
      debugPrint('DEBUG: kirimPesanan - Response: $res');

      final orderId = res['data']?['id'] ?? res['order_id'] ?? res['id'];
      final message =
          (res['message'] ?? res['msg'] ?? 'Berhasil membuat pesanan')
              .toString();

      // If user chose online payment, attempt to trigger payment flow
      if (paymentMethod == 'online') {
        try {
          final createdOrderId =
              res['data']?['id'] ?? res['order_id'] ?? res['id'];
          if (createdOrderId != null) {
            await PesananService().payOrder(
              int.parse(createdOrderId.toString()),
              'online',
            );
          }
        } catch (e) {
          debugPrint('Failed to perform online payment: $e');
          // Show non-blocking message but continue to status page
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Pembayaran online gagal: $e')),
            );
          }
        }
      }

      // Clear form fields on success
      jumlahC.clear();
      selectedLaundry = null;
      selectedLayanan = null;

      if (!mounted) return;
      setState(() => loading = false);

      // Show success message with order ID if available
      final displayMsg = orderId != null ? '$message (ID: $orderId)' : message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(displayMsg),
          duration: const Duration(seconds: 2),
        ),
      );

      // Wait a moment for backend to finish writing, then navigate
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => CustomerStatusPage(userId: widget.userId),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      debugPrint('DEBUG: kirimPesanan - Error: $e');
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membuat pesanan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pesan Layanan")),
      body: loadingData
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Laundry dropdown
                    const Text(
                      'Pilih Laundry',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButton<dynamic>(
                      value: selectedLaundry,
                      hint: const Text('Pilih laundry'),
                      isExpanded: true,
                      onChanged: (value) {
                        setState(() {
                          selectedLaundry = value;
                          selectedLayanan = null; // Reset layanan
                          layananList = []; // Clear layanan list
                        });
                        // Load layanan for selected laundry
                        if (value != null) {
                          // pass the whole laundry object so _loadLayanan can
                          // use embedded layanan if provided by the API
                          _loadLayanan(value);
                        }
                      },
                      items: laundryList.map<DropdownMenuItem<dynamic>>((e) {
                        return DropdownMenuItem<dynamic>(
                          value: e,
                          child: Text(
                            (e['nama_laundry'] ?? e['name'] ?? 'Laundry')
                                .toString(),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Layanan dropdown
                    const Text(
                      'Pilih Layanan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (loadingLayanan)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      )
                    else if (selectedLaundry == null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Pilih laundry terlebih dahulu',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else if (layananList.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Tidak ada layanan untuk laundry ini',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      DropdownButton<dynamic>(
                        value: selectedLayanan,
                        hint: const Text('Pilih layanan'),
                        isExpanded: true,
                        onChanged: (value) {
                          setState(() => selectedLayanan = value);
                        },
                        items: layananList.map<DropdownMenuItem<dynamic>>((e) {
                          return DropdownMenuItem<dynamic>(
                            value: e,
                            child: Text(
                              (e['nama_layanan'] ?? e['name'] ?? 'Layanan')
                                  .toString(),
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 16),

                    // Jumlah input
                    TextField(
                      controller: jumlahC,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah (kg)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Payment method
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Metode Pembayaran',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Column(
                      children: [
                        RadioMenuButton<String>(
                          value: 'offline',
                          groupValue: paymentMethod,
                          onChanged: (value) => setState(
                            () => paymentMethod = value ?? 'offline',
                          ),
                          child: const Text('Bayar di tempat (Cash)'),
                        ),
                        RadioMenuButton<String>(
                          value: 'online',
                          groupValue: paymentMethod,
                          onChanged: (value) =>
                              setState(() => paymentMethod = value ?? 'online'),
                          child: const Text('Bayar Online'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Submit button
                    ElevatedButton(
                      onPressed: loading ? null : kirimPesanan,
                      child: loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text("Kirim Pesanan"),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    jumlahC.dispose();
    super.dispose();
  }
}
