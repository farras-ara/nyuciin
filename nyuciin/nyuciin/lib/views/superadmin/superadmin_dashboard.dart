import 'package:flutter/material.dart';
import 'superadmin_manage_admins.dart';
import 'superadmin_reports.dart';
import 'superadmin_dashboard_stats.dart';
import 'superadmin_finance.dart';
import 'superadmin_transactions.dart';
import 'superadmin_verifikasi_page.dart';
import 'superadmin_settings.dart';

class SuperAdminDashboard extends StatefulWidget {
  final String? token;
  const SuperAdminDashboard({super.key, this.token});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  // sample stats (replace with real data later)
  int totalUsers = 1284;
  int totalLaundries = 72;
  int pendingVerifications = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            // Hero header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo.shade700, Colors.indigo.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(18),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.shield,
                      size: 34,
                      color: Colors.indigo.shade700,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Super Admin',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kelola seluruh sistem, verifikasi laundry, dan laporan',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SuperAdminSettings(),
                      ),
                    ),
                    icon: const Icon(Icons.settings, color: Colors.white),
                    tooltip: 'Pengaturan Sistem',
                  ),
                ],
              ),
            ),

            // Stats row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Users',
                      totalUsers.toString(),
                      Icons.people,
                      Colors.teal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      'Laundries',
                      totalLaundries.toString(),
                      Icons.local_laundry_service,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      'Verif',
                      pendingVerifications.toString(),
                      Icons.how_to_reg,
                      Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Feature grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8,
                ),
                child: GridView.count(
                  crossAxisCount: 2,
                  // reduce height of cards so they're not oversized
                  childAspectRatio: 1.8,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _featureCard(
                      context,
                      title: 'Dashboard Statistik',
                      icon: Icons.bar_chart,
                      color: Colors.indigo,
                      page: SuperAdminDashboardStats(token: widget.token),
                    ),
                    _featureCard(
                      context,
                      title: 'Manajemen Admin',
                      icon: Icons.admin_panel_settings,
                      color: Colors.deepPurple,
                      page: SuperAdminManageAdmins(token: widget.token),
                    ),
                    _featureCard(
                      context,
                      title: 'Manajemen Laundry',
                      icon: Icons.storefront,
                      color: Colors.teal,
                      page: const SuperAdminManageAdmins(),
                    ),
                    _featureCard(
                      context,
                      title: 'Manajemen Keuangan',
                      icon: Icons.account_balance_wallet,
                      color: Colors.green,
                      page: const SuperAdminFinance(),
                    ),
                    _featureCard(
                      context,
                      title: 'Laporan & Transaksi',
                      icon: Icons.receipt_long,
                      color: Colors.orange,
                      page: const SuperAdminTransactions(),
                    ),
                    _featureCard(
                      context,
                      title: 'Verifikasi Laundry',
                      icon: Icons.verified_user,
                      color: Colors.red,
                      page: const SuperAdminVerifikasiPage(),
                    ),
                    _featureCard(
                      context,
                      title: 'Manajemen Laporan',
                      icon: Icons.insert_chart,
                      color: Colors.blueGrey,
                      page: const SuperAdminReports(),
                    ),
                    _featureCard(
                      context,
                      title: 'Pengaturan Sistem',
                      icon: Icons.settings_applications,
                      color: Colors.brown,
                      page: const SuperAdminSettings(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Widget page,
  }) {
    return GestureDetector(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Buka',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, size: 18, color: Colors.black45),
            ],
          ),
        ),
      ),
    );
  }
}
