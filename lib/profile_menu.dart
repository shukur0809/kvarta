import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';
import 'user_profile_page.dart';

class ProfileMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      child: Container(
        margin: EdgeInsets.only(right: 8),
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFFFFA000),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.person, color: Colors.white, size: 20),
      ),
      onSelected: (value) {
        final auth = context.read<AuthProvider>();
        if (value == 'profile') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UserProfilePage(user: auth.currentUser!),
            ),
          );
        } else if (value == 'logout') {
          auth.logout();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 20),
              SizedBox(width: 12),
              Text('Mening profilim'),
            ],
          ),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 20, color: Colors.red),
              SizedBox(width: 12),
              Text('Chiqish', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }
}