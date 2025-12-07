class ApiConfig {
  static const String baseUrl =
      "http://localhost/backend/public/index.php?route="; // Gunakan localhost untuk Flutter Web

  static String login = "${baseUrl}login";
  static String getLaundry = "${baseUrl}laundry";
  static String getLayanan = "${baseUrl}layanan";
  static String buatPesanan = "${baseUrl}pesanan";
  static String statusPesanan = "${baseUrl}status";
  static String adminDashboard = "${baseUrl}dashboard";
}
