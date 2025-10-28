import 'package:flutter/material.dart';
import 'package:kvarta/profile_menu.dart';
import 'package:provider/provider.dart';
import 'home_provider.dart';
import 'all_contracts_page.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeProvider()..fetchData(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
           actions: [ProfileMenu()],
          backgroundColor: Color(0xFFFFF3CC),
          elevation: 0,
          centerTitle: true,
          title: Text('Mijoz 8 Shartnoma', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
        body: Consumer<HomeProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return Center(child: CircularProgressIndicator(color: Color(0xFFFFA000)));
            }
            return Column(
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Color(0xFFFFF3CC), shape: BoxShape.circle),
                        child: Icon(Icons.apartment, size: 32, color: Colors.brown),
                      ),
                      SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('BATO Buildings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text('${provider.contracts.length}ta uylar', style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildCard("Bo'sh uylar", '${provider.availableHouses}', Colors.green, Icons.check_circle),
                      SizedBox(width: 12),
                      _buildCard("Sotilgan", '${provider.soldHouses}', Colors.blue, Icons.home),
                    ],
                  ),
                ),
                SizedBox(height: 12),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildCard("Bron qilingan", '${provider.reservedHouses}', Colors.orange, Icons.bookmark),
                      SizedBox(width: 12),
                      _buildCard("Jami mijozlar", '${provider.totalClients}', Colors.red, Icons.people),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("So'nggi shartnomalar", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AllContractsPage(contracts: provider.contracts),
                        )),
                        child: Row(
                          children: [
                            Text('barchasi', style: TextStyle(color: Colors.grey[600])),
                            Icon(Icons.arrow_forward, size: 18, color: Colors.grey[600]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: provider.contracts.isEmpty
                      ? Center(child: Text('Ma\'lumot topilmadi', style: TextStyle(color: Colors.grey)))
                      : ListView.builder(
                          padding: EdgeInsets.only(bottom: 16),
                          itemCount: provider.contracts.length > 5 ? 5 : provider.contracts.length,
                          itemBuilder: (ctx, i) => _buildContract(provider, provider.contracts[i]),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(String title, String value, Color iconColor, IconData icon) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(color: Color(0xFFFFF9E6), borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: TextStyle(fontSize: 11, color: Colors.grey[700])),
                Icon(icon, color: iconColor, size: 20),
              ],
            ),
            SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildContract(HomeProvider provider, Map c) {
    String status = c['salestatus'] ?? 'available';
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(color: Color(0xFFFFF9E6), borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c['name'] ?? 'Noma\'lum', style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(height: 4),
                Text(c['address'] ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(status, style: TextStyle(
                color: provider.getStatusColor(status), 
                fontWeight: FontWeight.w600, 
                fontSize: 12,
              )),
              SizedBox(height: 4),
              Text(c['date'] ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}