import 'package:flutter/material.dart';
import 'order_page.dart'; // Yangi fayl

class HouseDetailPage extends StatelessWidget {
  final Map house;

  HouseDetailPage({required this.house});

  String getStatusText(String? status) {
    if (status == 'available') return 'Mavjud';
    if (status == 'sold') return 'Sotilgan';
    if (status == 'reserved') return 'Band';
    return 'Noma\'lum';
  }

  Color getStatusColor(String? status) {
    if (status == 'available') return Colors.green;
    if (status == 'sold') return Colors.red;
    if (status == 'reserved') return Colors.orange;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF9E6),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF3CC),
        elevation: 0,
        title: Text('Uy haqida', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
              ),
              child: Column(
                children: [
                  Icon(Icons.home, size: 70, color: Color(0xFFFFA000)),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: getStatusColor(house['salestatus']?.toString()),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      getStatusText(house['salestatus']?.toString()),
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  SizedBox(height: 20),
                  _buildInfoRow('Uy nomi', house['name']?.toString(), Icons.label),
                  _buildInfoRow('Maydon', '${house['size_sqm']?.toString() ?? 'N/A'} m²', Icons.square_foot),
                  _buildInfoRow('Qavat', house['floor']?.toString(), Icons.layers),
                  _buildInfoRow('Manzil', house['locationinfo']?.toString(), Icons.location_on),
                  _buildInfoRow('Narxi', house['sqmprice']?.toString(), Icons.attach_money),
                  if (house['client'] != null)
                    _buildInfoRow('Mijoz', house['client']?.toString(), Icons.person),
                  if (house['contractnumber'] != null)
                    _buildInfoRow('Shartnoma', house['contractnumber']?.toString(), Icons.description),
                ],
              ),
            ),
            SizedBox(height: 16),
            if (house['salestatus']?.toString() == 'available')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderPage(house: house),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFFA000),
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Buyurtma berish', style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value, IconData icon) {
    if (value == null || value.isEmpty || value == 'null') return SizedBox();
    
    return Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Color(0xFFFFA000), size: 22),
          SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(fontSize: 15, color: Colors.grey[600]),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              textAlign: TextAlign.right,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}