import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class InstallmentPaymentPage extends StatefulWidget {
  final Map house;
  final Map client;

  InstallmentPaymentPage({required this.house, required this.client});

  @override
  _InstallmentPaymentPageState createState() => _InstallmentPaymentPageState();
}

class _InstallmentPaymentPageState extends State<InstallmentPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _depositController = TextEditingController();
  final _monthsController = TextEditingController();
  final _interestController = TextEditingController();
  final _noteController = TextEditingController();
  bool isPercentInterest = true;
  bool isLoading = false;

  double get originalPrice => double.tryParse(widget.house['sqmprice']?.toString() ?? '0') ?? 0;
  double get depositAmount => double.tryParse(_depositController.text) ?? 0;
  int get months => int.tryParse(_monthsController.text) ?? 1;

  double get interestAmount {
    final interest = double.tryParse(_interestController.text) ?? 0;
    final remainingAmount = originalPrice - depositAmount;
    if (isPercentInterest) {
      return remainingAmount * (interest / 100);
    }
    return interest;
  }

  double get totalWithInterest => (originalPrice - depositAmount) + interestAmount;
  double get monthlyPayment => months > 0 ? totalWithInterest / months : 0;

  @override
  void dispose() {
    _depositController.dispose();
    _monthsController.dispose();
    _interestController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showInterestDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Foiz qo\'shish', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _interestController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: isPercentInterest ? 'Foiz (%)' : 'Summa',
                prefixIcon: Icon(Icons.percent, color: Color(0xFFFFA000)),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() {}),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => isPercentInterest = true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPercentInterest ? Color(0xFFFFA000) : Colors.grey[300],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text('Foiz (%)', style: TextStyle(color: isPercentInterest ? Colors.white : Colors.black)),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => isPercentInterest = false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !isPercentInterest ? Color(0xFFFFA000) : Colors.grey[300],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text('Summa', style: TextStyle(color: !isPercentInterest ? Colors.white : Colors.black)),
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

  String _buildFormBody(Map<String, String> formData) {
    return formData.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  String _getDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _submitContract(bool isReservation) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      // 1. Shartnoma yaratish (Insert via POST to api-in)
      final paymentContractJson = jsonEncode({
        "type": "installment",
        "deposit": depositAmount.toStringAsFixed(0),
        "months": months.toString(),
        "monthlyPayment": monthlyPayment.toStringAsFixed(0),
        "interest": interestAmount.toStringAsFixed(0),
      });

      final contractFormData = <String, String>{
        "clientid": widget.client['id'].toString(),
        "propertyid": widget.house['id'].toString(),
        "userid": "1",
        "saleprice": totalWithInterest.toStringAsFixed(0),
        "paymentcontract": paymentContractJson,
        "paymentstatus": isReservation ? "reserved" : "active",
        "approveddate": _getDateString(),
        "opendate": _getDateString(),
        "note": _noteController.text.isEmpty ? "Muddatli to'lov shartnomasi" : _noteController.text,
      };

      final contractBody = _buildFormBody(contractFormData);

      final contractResponse = await http.post(
        Uri.parse("https://d190.vips.uz/api-in/4/49/516"),
        headers: {
          "VIPS-API-Key": "DDrT009&3#1",
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: contractBody,
      );

      if (contractResponse.statusCode == 200 || contractResponse.statusCode == 201) {
        // 2. Uy statusini yangilash (Update via POST to api-in with where)
        final newStatus = isReservation ? "reserved" : "sold";
        final updateFormData = <String, String>{
          "salestatus": newStatus,
          "where": "id:${widget.house['id']}",
        };

        final updateBody = _buildFormBody(updateFormData);

        final updateResponse = await http.post(
          Uri.parse("https://d190.vips.uz/api-in/4/49/510"),
          headers: {
            "VIPS-API-Key": "DDrT009&3#1",
            "Content-Type": "application/x-www-form-urlencoded",
          },
          body: updateBody,
        );

        setState(() => isLoading = false);

        if (updateResponse.statusCode == 200 || updateResponse.statusCode == 204) {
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
        } else {
          _showErrorDialog('Uy statusini yangilashda xatolik yuz berdi. Status kodi: ${updateResponse.statusCode}\n${updateResponse.body}');
        }
      } else {
        setState(() => isLoading = false);
        _showErrorDialog('Shartnoma yaratishda xatolik yuz berdi. Status kodi: ${contractResponse.statusCode}\n${contractResponse.body}');
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showErrorDialog('Tarmoq xatosi: ${e.toString()}');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Xatolik'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: Color(0xFFFFA000), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF9E6),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF3CC),
        elevation: 0,
        centerTitle: true,
        title: Text('Muddatli to\'lov', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xFFFFA000)))
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                          Text('${originalPrice.toStringAsFixed(0)} so\'m', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),

                    _buildTextField(
                      controller: _depositController,
                      label: 'Boshlang\'ich to\'lov',
                      icon: Icons.payment,
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.isEmpty ? 'Boshlang\'ich to\'lovni kiriting' : null,
                      onChanged: (v) => setState(() {}),
                    ),
                    SizedBox(height: 16),

                    _buildTextField(
                      controller: _monthsController,
                      label: 'Necha oyga bo\'lib to\'laysiz',
                      icon: Icons.calendar_month,
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.isEmpty ? 'Oy sonini kiriting' : null,
                      onChanged: (v) => setState(() {}),
                    ),
                    SizedBox(height: 16),

                    if (months > 0 && depositAmount > 0)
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
                            Text('Oylik to\'lov:', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                            SizedBox(height: 8),
                            Text(
                              '${monthlyPayment.toStringAsFixed(0)} so\'m',
                              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFFFA000)),
                            ),
                            SizedBox(height: 8),
                            Text('$months oy davomida', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    SizedBox(height: 16),

                    GestureDetector(
                      onTap: _showInterestDialog,
                      child: Row(
                        children: [
                          Icon(Icons.percent, color: Colors.orange, size: 20),
                          SizedBox(width: 8),
                          Text('Foiz qo\'shish', style: TextStyle(color: Colors.orange, fontSize: 14, fontWeight: FontWeight.w500)),
                          if (interestAmount > 0) ...[
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.orange[100], borderRadius: BorderRadius.circular(8)),
                              child: Text('+${interestAmount.toStringAsFixed(0)}', style: TextStyle(color: Colors.orange[800], fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 16),

                    _buildTextField(
                      controller: _noteController,
                      label: 'Izoh (ixtiyoriy)',
                      icon: Icons.note,
                      maxLines: 3,
                      onChanged: (v) => setState(() {}),
                    ),
                    SizedBox(height: 24),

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
    int maxLines = 1,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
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