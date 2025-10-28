import 'package:flutter/material.dart';
import 'package:kvarta/profile_menu.dart';

class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
         actions: [ProfileMenu()],
        backgroundColor: Color(0xFFFFF3CC),
        elevation: 0,
        centerTitle: true,
        title: Text('Sozlamalar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit, size: 80, color: Color(0xFFFFA000)),
            SizedBox(height: 16),
            Text('Sozlamalar sahifasi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}