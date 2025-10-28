import 'package:flutter/material.dart';

class AllContractsPage extends StatelessWidget {
  final List contracts;

  AllContractsPage({required this.contracts});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF3CC),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text('Barcha shartnomalar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: contracts.isEmpty
          ? Center(child: Text('Ma\'lumot topilmadi', style: TextStyle(color: Colors.grey, fontSize: 16)))
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: contracts.length,
              itemBuilder: (ctx, i) => _buildContract(contracts[i]),
            ),
    );
  }

  Widget _buildContract(Map c) {
    String status = c['salestatus'] ?? 'available';
    Color statusColor = status == 'available' ? Colors.green : status == 'reserved' ? Colors.orange : Colors.red;
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c['name'] ?? 'Noma\'lum', style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(height: 4),
                Text(c['locationinfo'] ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 12)),
              SizedBox(height: 4),
              Text(c['size_sqm']?.toString() ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}