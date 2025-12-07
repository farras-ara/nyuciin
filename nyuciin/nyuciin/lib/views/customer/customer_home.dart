import 'package:flutter/material.dart';
import '../../services/laundry_service.dart';
import 'customer_order_page.dart';
import 'customer_status_page.dart';
import 'customer_profile_page.dart';

class CustomerHome extends StatefulWidget {
  final Map<String, dynamic>? user;
  const CustomerHome({super.key, this.user});

  @override
  CustomerHomeState createState() => CustomerHomeState();
}

class CustomerHomeState extends State<CustomerHome> {
  List laundry = [];
  final searchC = TextEditingController();
  int? userId;

  @override
  void initState() {
    super.initState();
    // extract user id if available
    print('CustomerHome.initState - received user: ${widget.user}');
    if (widget.user != null) {
      final idVal = widget.user!['id'] ?? widget.user!['user_id'];
      if (idVal is int) {
        userId = idVal;
      } else if (idVal != null) {
        userId = int.tryParse(idVal.toString());
      }
    }
    loadData();
  }

  loadData() async {
    try {
      final list = await LaundryService().getLaundryList();
      laundry = list ?? [];
    } catch (e) {
      laundry = [];
      // keep lightweight logging for debugging
      print('Failed to load laundry list: $e');
    }
    setState(() {});
  }

  List<Map<String, String>> promos = [
    {"title": "Diskon 20%", "subtitle": "Cuci kiloan hari ini"},
    {"title": "Gratis Antar", "subtitle": "Untuk pemesanan pertama"},
    {"title": "Cuci Cepat", "subtitle": "Selesai dalam 24 jam"},
  ];
  String query = '';

  @override
  Widget build(BuildContext context) {
    final displayName = widget.user != null
        ? (widget.user!['name'] ?? widget.user!['email'] ?? '')
        : '';

    // filter laundry by query
    final filteredLaundry = query.isEmpty
        ? laundry
        : laundry
              .where(
                (e) => (e['nama_laundry'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()),
              )
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Cari Laundry'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          if (userId != null)
            IconButton(
              icon: const Icon(Icons.list_alt),
              tooltip: 'Status Pesanan',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CustomerStatusPage(userId: userId!),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Akun',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CustomerProfilePage(user: widget.user),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await loadData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome banner
                Card(
                  color: Colors.deepPurple.shade50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        (displayName.isNotEmpty
                            ? displayName[0].toUpperCase()
                            : 'U'),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      'Halo, ${displayName.isNotEmpty ? displayName : 'Pengguna'}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Cari layanan cuci terbaik di sekitarmu',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () {},
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Promo carousel
                SizedBox(
                  height: 120,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.9),
                    itemCount: promos.length,
                    itemBuilder: (context, i) {
                      final p = promos[i];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          color: Colors.deepPurple.shade100,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  (p['title'] ?? '').toString(),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text((p['subtitle'] ?? '').toString()),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Search bar
                TextField(
                  controller: searchC,
                  decoration: InputDecoration(
                    hintText: 'Cari laundry (nama, lokasi)...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              searchC.clear();
                              setState(() => query = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 12,
                    ),
                  ),
                  onChanged: (v) => setState(() => query = v.trim()),
                ),

                const SizedBox(height: 12),

                // Quick actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _quickAction(Icons.add_shopping_cart, 'Pesan', () {
                      if (userId != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CustomerOrderPage(userId: userId!),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('User ID tidak tersedia'),
                          ),
                        );
                      }
                    }),
                    _quickAction(Icons.receipt_long, 'Status', () {
                      if (userId != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CustomerStatusPage(userId: userId!),
                          ),
                        );
                      }
                    }),
                    _quickAction(Icons.favorite_border, 'Favorit', () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fitur Favorit segera hadir'),
                        ),
                      );
                    }),
                  ],
                ),

                const SizedBox(height: 16),

                // Laundry list
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hasil Pencarian',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${filteredLaundry.length} hasil',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (filteredLaundry.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Center(
                      child: Text(
                        query.isEmpty
                            ? 'Tidak ada laundry tersedia.'
                            : 'Tidak ditemukan untuk "$query"',
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredLaundry.length,
                    itemBuilder: (context, i) {
                      final item = filteredLaundry[i] ?? {};
                      final nama = (item['nama_laundry'] ?? 'Laundry')
                          .toString();
                      final lokasi = (item['lokasi'] ?? '-').toString();
                      final laundryId = item['id'] is int
                          ? item['id']
                          : int.tryParse((item['id'] ?? '').toString());
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.grey.shade200,
                                ),
                                child: const Icon(
                                  Icons.local_laundry_service,
                                  size: 36,
                                  color: Colors.deepPurple,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nama.toString(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      lokasi.toString(),
                                      style: const TextStyle(
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                children: [
                                  ElevatedButton(
                                    onPressed:
                                        laundryId != null && userId != null
                                        ? () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    CustomerOrderPage(
                                                      userId: userId!,
                                                      initialLaundryId:
                                                          laundryId,
                                                    ),
                                              ),
                                            );
                                          }
                                        : null,
                                    child: const Text('Pesan'),
                                  ),
                                  const SizedBox(height: 6),
                                  IconButton(
                                    icon: const Icon(Icons.info_outline),
                                    onPressed: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text('Info $nama')),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: userId != null
          ? FloatingActionButton(
              child: const Icon(Icons.add_shopping_cart),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CustomerOrderPage(userId: userId!),
                  ),
                );
              },
            )
          : null,
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: Colors.deepPurple.shade100,
              child: Icon(icon, color: Colors.deepPurple),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchC.dispose();
    super.dispose();
  }
}
