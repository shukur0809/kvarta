import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'nav_provider.dart';

class BottomNavBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<NavProvider>(
      builder: (ctx, nav, _) => Container(
        decoration: BoxDecoration(
          color: Color(0xFFFFF9E6),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildItem(context, Icons.home, 0, nav.currentIndex),
            _buildItem(context, Icons.description, 1, nav.currentIndex),
            _buildAddButton(context, nav.currentIndex),
            _buildItem(context, Icons.person, 3, nav.currentIndex),
            _buildItem(context, Icons.edit, 4, nav.currentIndex),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext ctx, IconData icon, int index, int current) {
    final active = index == current;
    return GestureDetector(
      onTap: () => ctx.read<NavProvider>().setIndex(index),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: active ? Color(0xFFFFA000) : Colors.grey[600], size: 26),
      ),
    );
  }

  Widget _buildAddButton(BuildContext ctx, int current) {
    final active = 2 == current;
    return GestureDetector(
      onTap: () => ctx.read<NavProvider>().setIndex(2),
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? Color(0xFFFFA000) : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Color(0xFFFFA000), width: 2),
        ),
        child: Icon(Icons.add, color: active ? Colors.white : Color(0xFFFFA000), size: 28),
      ),
    );
  }
}