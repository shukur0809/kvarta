import 'package:flutter/material.dart';
import 'package:kvarta/profile_menu.dart';
import 'package:provider/provider.dart';
import 'house_provider.dart';
import 'package:kvarta/house_detail_page.dart';

class DocumentsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HouseProvider()..fetchContracts(),
      child: Scaffold(
        backgroundColor: Color(0xFFFFF9E6),
        appBar: AppBar(
           actions: [ProfileMenu()],
          backgroundColor: Color(0xFFFFF3CC),
          elevation: 0,
          centerTitle: true,
          title: Text('UYLAR', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
        body: Consumer<HouseProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return Center(child: CircularProgressIndicator(color: Color(0xFFFFA000)));
            }
            return Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(child: _buildAreaDropdown(provider)),
                      SizedBox(width: 12),
                      Expanded(child: _buildStatusDropdown(provider)),
                    ],
                  ),
                ),
                Expanded(
                  child: provider.filteredContracts.isEmpty
                      ? Center(child: Text('Ma\'lumot topilmadi'))
                      : ListView(
                          padding: EdgeInsets.all(16),
                          children: provider.groupByFloor().entries.map((entry) {
                            return _buildFloor(context, '${entry.key}-qavat', entry.value);
                          }).toList(),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAreaDropdown(HouseProvider provider) {
    return PopupMenuButton<String>(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(provider.selectedArea, style: TextStyle(fontSize: 14), overflow: TextOverflow.ellipsis)),
            Icon(Icons.keyboard_arrow_down, size: 20),
          ],
        ),
      ),
      onSelected: provider.setArea,
      itemBuilder: (context) => [
        PopupMenuItem(value: 'barcha kv.m', child: Text('barcha kv.m')),
        ...provider.uniqueAreas.map((a) => PopupMenuItem(value: a, child: Text('$a m²'))),
      ],
    );
  }

  Widget _buildStatusDropdown(HouseProvider provider) {
    return PopupMenuButton<String>(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                provider.selectedStatus == 'barcha status' ? 'barcha status' : 
                provider.selectedStatus == 'available' ? 'mavjud' : 
                provider.selectedStatus == 'sold' ? 'sotilgan' : 'band', 
                style: TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.keyboard_arrow_down, size: 20),
          ],
        ),
      ),
      onSelected: provider.setStatus,
      itemBuilder: (context) => [
        PopupMenuItem(value: 'barcha status', child: Text('barcha status')),
        PopupMenuItem(value: 'available', child: Text('mavjud')),
        PopupMenuItem(value: 'sold', child: Text('sotilgan')),
        PopupMenuItem(value: 'reserved', child: Text('band')),
      ],
    );
  }

  Widget _buildFloor(BuildContext context, String name, List houses) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFFF3CC),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3.2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: houses.length,
            itemBuilder: (context, i) => _buildApartment(context, houses[i]),
          ),
        ],
      ),
    );
  }

  Widget _buildApartment(BuildContext context, Map house) {
    String status = house['salestatus']?.toString() ?? 'available';
    bool available = status == 'available';
    bool sold = status == 'sold';
    
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HouseDetailPage(house: house))),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              available ? Icons.check_circle : (sold ? Icons.cancel : Icons.watch_later),
              color: available ? Colors.green : (sold ? Colors.red : Colors.orange),
              size: 18,
            ),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                '${house['name'] ?? 'N/A'}, ${house['size_sqm'] ?? 'N/A'} m²',
                style: TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}