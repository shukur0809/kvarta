import 'package:flutter/material.dart';

class CashPaymentPage extends StatefulWidget {
  final Map house;
  final Map client;

  CashPaymentPage({required this.house, required this.client});

  @override
  _CashPaymentPageState createState() => _CashPaymentPageState();
}

class _CashPaymentPageState extends State<CashPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _depositController = TextEditingController();
  final _discountController = TextEditingController();
  bool isPercentDiscount = true;

  double get originalPrice => double.tryParse(widget.house['sqmprice']?.toString() ?? '0') ?? 0;

  double get discountAmount {
    final discount = double.tryParse(_discountController.text) ?? 0;
    if (isPercentDiscount) {
      return originalPrice * (discount / 100);
    }
    return discount;
  }

  double get finalPrice => originalPrice - discountAmount;
  double get depositAmount => double.tryParse(_depositController.text) ?? 0;
  double get remainingDebt => finalPrice - depositAmount;

  @override
  void dispose() {
    _depositController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  void _showDiscountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Chegirma', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _discountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: isPercentDiscount ? 'Foiz (%)' : 'Summa',
                prefixIcon: Icon(Icons.discount, color: Color(0xFFFFA000)),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() {}),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => isPercentDiscount = true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPercentDiscount ? Color(0xFFFFA000) : Colors.grey[300],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text('Foiz (%)', style: TextStyle(color: isPercentDiscount ? Colors.white : Colors.black)),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => isPercentDiscount = false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !isPercentDiscount ? Color(0xFFFFA000) : Colors.grey[300],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text('Summa', style: TextStyle(color: !isPercentDiscount ? Colors.white : Colors.black)),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {});
              Navigator.pop(context);
            },
            child: Text('Saqlash', style: TextStyle(color: Color(0xFFFFA000), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _submitContract(bool isReservation) {
    if (_formKey.currentState!.validate()) {
      final action = isReservation ? 'bron qilindi' : 'tasdiqlandi';
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Text('Muvaffaqiyatli'),
            ],
          ),
          content: Text('Shartnoma muvaffaqiyatli $action!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text('OK', style: TextStyle(color: Color(0xFFFFA000), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF9E6),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF3CC),
        elevation: 0,
        centerTitle: true,
        title: Text('Narx to\'lov', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // To'liq narx
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('To\'liq narx', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                    SizedBox(height: 8),
                    Text(
                      '${originalPrice.toStringAsFixed(0)} so\'m',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),

              // Hozir to'lov
              _buildTextField(
                controller: _depositController,
                label: 'Hozir to\'lov',
                icon: Icons.payment,
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'To\'lov miqdorini kiriting' : null,
                onChanged: (v) => setState(() {}),
              ),
              SizedBox(height: 16),

              // Qolgan qarz
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFFFA000), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Qolgan qarz:', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                    SizedBox(height: 8),
                    Text(
                      '${remainingDebt > 0 ? remainingDebt.toStringAsFixed(0) : '0'} so\'m',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: remainingDebt > 0 ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),

              // Chegirma
              GestureDetector(
                onTap: _showDiscountDialog,
                child: Row(
                  children: [
                    Icon(Icons.discount, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Qo\'shimcha / chegirma',
                      style: TextStyle(color: Colors.blue, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    if (discountAmount > 0) ...[
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '-${discountAmount.toStringAsFixed(0)}',
                          style: TextStyle(color: Colors.green[800], fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Tugmalar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _submitContract(false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFFA000),
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Shartnomani tasdiqlash', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _submitContract(true),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Color(0xFFFFA000), width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Shartnomani bron qilish', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFFA000))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Color(0xFFFFA000)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Color(0xFFFFA000), width: 2)),
      ),
    );
  }
}