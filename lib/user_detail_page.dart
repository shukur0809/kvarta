import 'package:flutter/material.dart';

class UserDetailPage extends StatelessWidget {
  final Map<String, dynamic> user;

  const UserDetailPage({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF3CC),
        elevation: 0,
        centerTitle: true,
        title: Text('Ma\'lumotlar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header qismi
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Color(0xFFFFF3CC),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Color(0xFFFFA000),
                    child: Text(
                      user['name']?[0]?.toUpperCase() ?? '?',
                      style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    user['name'] ?? 'Noma\'lum',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Ma'lumotlar qismi
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: user.entries.map((entry) {
                  return _buildInfoCard(
                    _getIconForKey(entry.key),
                    _formatKey(entry.key),
                    entry.value?.toString() ?? 'Ma\'lumot yo\'q',
                  );
                }).toList(),
              ),
            ),

            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Color(0xFFFFF3CC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Color(0xFFFFA000), size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForKey(String key) {
    switch (key.toLowerCase()) {
      case 'name':
      case 'fullname':
        return Icons.person;
      case 'email':
        return Icons.email;
      case 'phone':
      case 'telephone':
        return Icons.phone;
      case 'address':
      case 'location':
        return Icons.location_on;
      case 'age':
      case 'birthday':
        return Icons.cake;
      case 'company':
      case 'work':
        return Icons.business;
      default:
        return Icons.info;
    }
  }

  String _formatKey(String key) {
    switch (key.toLowerCase()) {
      case 'name':
        return 'Ism';
      case 'email':
        return 'Email';
      case 'phone':
        return 'Telefon';
      case 'address':
        return 'Manzil';
      case 'age':
        return 'Yosh';
      case 'company':
        return 'Kompaniya';
      default:
        return key[0].toUpperCase() + key.substring(1);
    }
  }
}