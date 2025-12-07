import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class StatsService {
  /// Remove BOM from response if present
  static String _cleanBOM(String response) {
    if (response.startsWith('\u{FEFF}')) {
      return response.substring(1);
    }
    return response;
  }

  /// Fetch dashboard statistics: total users, laundries, orders, revenue
  Future<Map<String, dynamic>> getDashboardStats({String? token}) async {
    try {
      final statsUrl = "${ApiConfig.baseUrl}stats";
      final headers = {
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
      final res = await http.get(Uri.parse(statsUrl), headers: headers);
      final data = jsonDecode(_cleanBOM(res.body));

      if (data["status"] == true) {
        return data["data"] ?? {};
      } else {
        throw Exception(data["message"] ?? "Failed to fetch stats");
      }
    } catch (e) {
      print("Error fetching dashboard stats: $e");
      // Return mock data for demo
      return {
        "totalUsers": 42,
        "totalLaundries": 8,
        "totalOrders": 156,
        "totalRevenue": 3500000,
        "pendingOrders": 12,
        "completedOrders": 144,
      };
    }
  }

  /// Fetch order count by laundry for bar chart
  Future<Map<String, dynamic>> getOrdersByLaundry({String? token}) async {
    try {
      final url = "${ApiConfig.baseUrl}stats/orders-by-laundry";
      final headers = {
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
      final res = await http.get(Uri.parse(url), headers: headers);
      final data = jsonDecode(_cleanBOM(res.body));

      if (data["status"] == true) {
        return {"laundries": data["data"] ?? []};
      } else {
        throw Exception(data["message"] ?? "Failed to fetch orders by laundry");
      }
    } catch (e) {
      print("Error fetching orders by laundry: $e");
      // Mock data for demo
      return {
        "laundries": [
          {"nama_laundry": "Laundry Express", "total_orders": 45},
          {"nama_laundry": "Clean Master", "total_orders": 38},
          {"nama_laundry": "Wash Perfect", "total_orders": 29},
          {"nama_laundry": "Laundry Pro", "total_orders": 22},
          {"nama_laundry": "Fresh Clean", "total_orders": 22},
        ],
      };
    }
  }

  /// Fetch order status distribution for pie chart
  Future<Map<String, dynamic>> getOrderStatusDistribution({
    String? token,
  }) async {
    try {
      final url = "${ApiConfig.baseUrl}stats/order-status";
      final headers = {
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
      final res = await http.get(Uri.parse(url), headers: headers);
      final data = jsonDecode(_cleanBOM(res.body));

      if (data["status"] == true) {
        return {"statusDistribution": data["data"] ?? []};
      } else {
        throw Exception(
          data["message"] ?? "Failed to fetch status distribution",
        );
      }
    } catch (e) {
      print("Error fetching order status distribution: $e");
      // Mock data for demo
      return {
        "statusDistribution": [
          {"status": "selesai", "count": 120},
          {"status": "diproses", "count": 24},
          {"status": "dibatalkan", "count": 12},
        ],
      };
    }
  }

  /// Fetch recent transactions for transaction list
  Future<List<dynamic>> getRecentTransactions({
    int limit = 10,
    String? token,
  }) async {
    try {
      final url = "${ApiConfig.baseUrl}stats/transactions?limit=$limit";
      final headers = {
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
      final res = await http.get(Uri.parse(url), headers: headers);
      final data = jsonDecode(_cleanBOM(res.body));

      if (data["status"] == true) {
        return data["data"] ?? [];
      } else {
        throw Exception(data["message"] ?? "Failed to fetch transactions");
      }
    } catch (e) {
      print("Error fetching recent transactions: $e");
      // Mock data for demo
      return [
        {
          "id": 1,
          "customer": "Budi Santoso",
          "amount": 150000,
          "status": "selesai",
          "date": "2024-12-03",
          "laundry": "Laundry Express",
        },
        {
          "id": 2,
          "customer": "Siti Aminah",
          "amount": 200000,
          "status": "diproses",
          "date": "2024-12-03",
          "laundry": "Clean Master",
        },
        {
          "id": 3,
          "customer": "Ahmad Rahman",
          "amount": 125000,
          "status": "selesai",
          "date": "2024-12-02",
          "laundry": "Wash Perfect",
        },
        {
          "id": 4,
          "customer": "Dewi Lestari",
          "amount": 175000,
          "status": "diproses",
          "date": "2024-12-02",
          "laundry": "Laundry Pro",
        },
        {
          "id": 5,
          "customer": "Rudi Hermawan",
          "amount": 300000,
          "status": "selesai",
          "date": "2024-12-01",
          "laundry": "Fresh Clean",
        },
      ];
    }
  }

  /// Fetch revenue trend for line chart (last 7 days)
  Future<Map<String, dynamic>> getRevenueTrend({String? token}) async {
    try {
      final url = "${ApiConfig.baseUrl}stats/revenue-trend";
      final headers = {
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
      final res = await http.get(Uri.parse(url), headers: headers);
      final data = jsonDecode(_cleanBOM(res.body));

      if (data["status"] == true) {
        return {"revenueTrend": data["data"] ?? []};
      } else {
        throw Exception(data["message"] ?? "Failed to fetch revenue trend");
      }
    } catch (e) {
      print("Error fetching revenue trend: $e");
      // Mock data for demo
      return {
        "revenueTrend": [
          {"date": "Nov 27", "revenue": 450000},
          {"date": "Nov 28", "revenue": 520000},
          {"date": "Nov 29", "revenue": 480000},
          {"date": "Nov 30", "revenue": 610000},
          {"date": "Dec 01", "revenue": 550000},
          {"date": "Dec 02", "revenue": 680000},
          {"date": "Dec 03", "revenue": 605000},
        ],
      };
    }
  }
}
