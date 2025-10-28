import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserProvider extends ChangeNotifier {
  List<dynamic> users = [];
  bool isLoading = true;

  Future<void> fetchUsers() async {
    try {
      final response = await http.post(
        Uri.parse("https://d190.vips.uz/api/4/49/511"),
        headers: {"VIPS-API-Key": "DDrT009&3#1"},
      );
      if (response.statusCode == 200) {
        users = jsonDecode(response.body);
      }
    } catch (e) {
      // Xatolik
    }
    isLoading = false;
    notifyListeners();
  }
}