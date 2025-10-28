import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthProvider extends ChangeNotifier {
  bool isAuthenticated = false;
  bool isLoading = false;
  String errorMessage = '';
  Map<String, dynamic>? currentUser;

  Future<void> login(String name, String password) async {
    if (name.isEmpty || password.isEmpty) {
      errorMessage = 'Ism va parolni kiriting';
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse("https://d190.vips.uz/api/4/49/517"),
        headers: {"VIPS-API-Key": "DDrT009&3#1"},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        
        var user = data.firstWhere(
          (user) => user['name'] == name && user['password'] == password,
          orElse: () => null,
        );

        if (user != null) {
          currentUser = user;
          isAuthenticated = true;
        } else {
          errorMessage = 'Ism yoki parol xato';
        }
      } else {
        errorMessage = 'Server bilan muammo';
      }
    } catch (e) {
      errorMessage = 'Internet bilan muammo';
    }

    isLoading = false;
    notifyListeners();
  }

  void logout() {
    isAuthenticated = false;
    currentUser = null;
    notifyListeners();
  }

  void clearError() {
    errorMessage = '';
    notifyListeners();
  }
}