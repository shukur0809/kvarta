import 'package:flutter/material.dart';
import 'package:kvarta/profile_menu.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'user_detail_page.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserProvider()..fetchUsers(),
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
           actions: [ProfileMenu()],
          backgroundColor: Color(0xFFFFF3CC),
          elevation: 0,
          centerTitle: true,
          title: Text('Foydalanuvchilar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
        body: Consumer<UserProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return Center(child: CircularProgressIndicator(color: Color(0xFFFFA000)));
            }
            if (provider.users.isEmpty) {
              return Center(child: Text('Ma\'lumot topilmadi', style: TextStyle(fontSize: 16, color: Colors.grey)));
            }
            return ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: provider.users.length,
              itemBuilder: (context, index) {
                final user = provider.users[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 12),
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
                  child: ListTile(
                    contentPadding: EdgeInsets.all(16),
                    leading: CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFFFA000),
                      child: Text(
                        user['fullname']?[0]?.toUpperCase() ?? '?',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      user['fullname'] ?? 'Noma\'lum',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 4),
                        if (user['email'] != null)
                          Text(user['email'], style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                        if (user['phone'] != null)
                          Text(user['phone'], style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                      ],
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserDetailPage(user: user),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}