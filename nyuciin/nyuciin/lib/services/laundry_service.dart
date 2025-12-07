import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class LaundryService {
  static String _cleanBOM(String response) {
    if (response.startsWith('\u{FEFF}')) return response.substring(1);
    return response;
  }

  Future<List<Map<String, dynamic>>> getLaundryList({String? token}) async {
    final url = ApiConfig.getLaundry;
    final headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final res = await http.get(Uri.parse(url), headers: headers);
    final data = json.decode(_cleanBOM(res.body));

    final list = data['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<bool> createLaundry({
    required String nama,
    String? alamat,
    String? noHp,
    String? token,
  }) async {
    final url = ApiConfig.baseUrl + 'laundry';
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final body = json.encode({'nama': nama, 'alamat': alamat, 'no_hp': noHp});

    final res = await http.post(Uri.parse(url), headers: headers, body: body);
    final data = json.decode(_cleanBOM(res.body));
    return data['status'] == true;
  }

  Future<bool> updateLaundry({
    required int id,
    required String nama,
    String? alamat,
    String? noHp,
    String? token,
  }) async {
    final url = ApiConfig.baseUrl + 'laundry&id=$id';
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final body = json.encode({'nama': nama, 'alamat': alamat, 'no_hp': noHp});

    final res = await http.put(Uri.parse(url), headers: headers, body: body);
    final data = json.decode(_cleanBOM(res.body));
    return data['status'] == true;
  }

  Future<bool> deleteLaundry({required int id, String? token}) async {
    final url = ApiConfig.baseUrl + 'laundry&id=$id';
    final headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final res = await http.delete(Uri.parse(url), headers: headers);
    final data = json.decode(_cleanBOM(res.body));
    return data['status'] == true;
  }
}
