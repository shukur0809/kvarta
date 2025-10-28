import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'contract_form_page.dart'; // Yangi fayl

class OrderPage extends StatefulWidget {
  final Map house;

  OrderPage({required this.house});

  @override
  _OrderPageState createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  List<dynamic> clients = [];
  bool isLoading = true;
  Map<String, dynamic>? selectedClient;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    fetchClients();
  }

  Future<void> fetchClients() async {
    try {
      final response = await http.post(
        Uri.parse("https://d190.vips.uz/api/4/49/511"),
        headers: {"VIPS-API-Key": "DDrT009&3#1"},
      );
      if (response.statusCode == 200) {
        setState(() {
          clients = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  List<dynamic> get filteredClients {
    if (searchQuery.isEmpty) return clients;
    return clients.where((client) {
      final name = client['fullname']?.toString().toLowerCase() ?? '';
      final phone = client['phone']?.toString().toLowerCase() ?? '';
      final passport = client['passportnum']?.toString().toLowerCase() ?? '';
      return name.contains(searchQuery.toLowerCase()) ||
          phone.contains(searchQuery.toLowerCase()) ||
          passport.contains(searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF9E6),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF3CC),
        elevation: 0,
        centerTitle: true,
        title: Text('Shartnoma tuzish', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Uy ma'lumoti
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            margin: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: Row(
              children: [
                Icon(Icons.home, color: Color(0xFFFFA000), size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.house['name']?.toString() ?? 'Uy',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${widget.house['size_sqm']?.toString() ?? 'N/A'} m² • ${widget.house['floor']?.toString() ?? 'N/A'} qavat',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Qidiruv
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Mijozni qidirish...',
                prefixIcon: Icon(Icons.search, color: Color(0xFFFFA000)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          SizedBox(height: 16),

          // Mijozlar ro'yxati
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator(color: Color(0xFFFFA000)))
                : filteredClients.isEmpty
                    ? Center(child: Text('Mijoz topilmadi', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredClients.length,
                        itemBuilder: (context, index) {
                          final client = filteredClients[index];
                          final isSelected = selectedClient?['id'] == client['id'];
                          return GestureDetector(
                            onTap: () => setState(() => selectedClient = client),
                            child: Container(
                              margin: EdgeInsets.only(bottom: 12),
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? Color(0xFFFFA000) : Colors.transparent,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                                ],
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: isSelected ? Color(0xFFFFA000) : Colors.grey[300],
                                    child: Text(
                                      client['fullname']?[0]?.toUpperCase() ?? '?',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          client['fullname'] ?? 'Noma\'lum',
                                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                        ),
                                        if (client['passportnum'] != null)
                                          Text(
                                            'Pasport: ${client['passportnum']}',
                                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                          ),
                                        if (client['phone'] != null)
                                          Text(
                                            'Tel: ${client['phone']}',
                                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(Icons.check_circle, color: Color(0xFFFFA000), size: 28),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // Shartnomani boshlash tugmasi
          if (selectedClient != null)
            Container(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ContractFormPage(
                          house: widget.house,
                          client: selectedClient!,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFFA000),
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Shartnomani boshlash',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}