import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HouseProvider extends ChangeNotifier {
  List contracts = [];
  bool isLoading = true;
  String selectedArea = 'barcha kv.m';
  String selectedStatus = 'barcha status';

  Future<void> fetchContracts() async {
    try {
      final response = await http.post(
        Uri.parse("https://d190.vips.uz/api/4/49/510"),
        headers: {"VIPS-API-Key": "DDrT009&3#1"},
      );
      if (response.statusCode == 200) {
        contracts = jsonDecode(response.body);
      }
    } catch (e) {
      // Xatolik
    }
    isLoading = false;
    notifyListeners();
  }

  void setArea(String area) {
    selectedArea = area;
    notifyListeners();
  }

  void setStatus(String status) {
    selectedStatus = status;
    notifyListeners();
  }

  List get filteredContracts {
    return contracts.where((h) {
      bool areaMatch = selectedArea == 'barcha kv.m' || h['size_sqm']?.toString() == selectedArea;
      bool statusMatch = selectedStatus == 'barcha status' || h['salestatus']?.toString() == selectedStatus;
      return areaMatch && statusMatch;
    }).toList();
  }

  Map<int, List> groupByFloor() {
    Map<int, List> floors = {};
    for (var house in filteredContracts) {
      int floor = int.tryParse(house['floor']?.toString() ?? '0') ?? 0;
      if (floor == 0) continue;
      if (!floors.containsKey(floor)) floors[floor] = [];
      floors[floor]!.add(house);
    }
    var sortedKeys = floors.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (var k in sortedKeys) k: floors[k]!};
  }

  Set<String> get uniqueAreas {
    return contracts
        .map((h) => h['size_sqm']?.toString() ?? '')
        .where((a) => a.isNotEmpty && a != 'null')
        .toSet();
  }
}