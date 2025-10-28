import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'nav_provider.dart';
import 'auth_provider.dart';
import 'bottom_nav_bar.dart';
import 'login_page.dart';
import 'home_page.dart';
import 'documents_page.dart';
import 'add_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';

void main() => runApp(
  MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => NavProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
    ],
    child: MyApp(),
  ),
);

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) => 
          auth.isAuthenticated ? MainScreen() : LoginPage(),
      ),
    );
  }
}

class MainScreen extends StatelessWidget {
  final pages = [
    HomePage(),
    DocumentsPage(),
    AddPage(),
    ProfilePage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<NavProvider>(
        builder: (ctx, nav, _) => pages[nav.currentIndex],
      ),
      bottomNavigationBar: BottomNavBar(),
    );
  }
}