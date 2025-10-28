import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomeProvider extends ChangeNotifier {
  List contracts = [];
  bool isLoading = true;
  int totalClients = 0;

  int get availableHouses => contracts.where((h) => h['salestatus'] == 'available').length;
  int get soldHouses => contracts.where((h) => h['salestatus'] == 'sold').length;
  int get reservedHouses => contracts.where((h) => h['salestatus'] == 'reserved').length;

  Future<void> fetchData() async {
    await Future.wait([fetchContracts(), fetchClients()]);
    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchContracts() async {
    try {
      final response = await http.post(
        Uri.parse("https://d190.vips.uz/api/4/49/510"),
        headers: {"VIPS-API-Key": "DDrT009&3#1"},
      );
      if (response.statusCode == 200) {
        contracts = jsonDecode(response.body);
      }
    } catch (e) {}
  }

  Future<void> fetchClients() async {
    try {
      final response = await http.post(
        Uri.parse("https://d190.vips.uz/api/4/49/511"),
        headers: {
          "VIPS-API-Key": "DDrT009&3#1",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"columns": ["id"]}),
      );
      if (response.statusCode == 200) {
        totalClients = (jsonDecode(response.body) as List).length;
      }
    } catch (e) {}
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'reserved':
        return Colors.orange;
      case 'sold':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case 'available':
        return Icons.check_circle;
      case 'reserved':
        return Icons.bookmark;
      case 'sold':
        return Icons.home;
      default:
        return Icons.help_outline;
    }
  }
}