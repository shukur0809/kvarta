import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:kvarta/profile_menu.dart';
import 'profile_page.dart'; // Make sure this file contains ProfilePage widget

class AddPage extends StatefulWidget {
  @override
  _AddPageState createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passportController = TextEditingController();
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();
  final _emailController = TextEditingController();
  
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  DateTime _registerDate = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passportController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: Color(0xFFFFF9E6),
      appBar: AppBar(
         actions: [ProfileMenu()],
        backgroundColor: Color(0xFFFFF3CC),
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Yangi mijoz qo\'shish',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: isTablet ? 20 : 18),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(isTablet ? 24 : 16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildImageSection(isTablet),
                  SizedBox(height: 20),
                  _buildInfoCard(isTablet),
                  SizedBox(height: 24),
                  _buildSaveButton(isTablet),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Color(0xFFFFA000)),
                      SizedBox(height: 16),
                      Text('Saqlanmoqda...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageSection(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        children: [
          Text('Rasm (ixtiyoriy)', style: TextStyle(fontSize: isTablet ? 18 : 16, fontWeight: FontWeight.w600, color: Colors.grey[700])),
          SizedBox(height: 16),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: isTablet ? 140 : 110,
              height: isTablet ? 140 : 110,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFFFFA000), width: 3),
              ),
              child: _selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(70),
                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo, size: isTablet ? 36 : 30, color: Color(0xFFFFA000)),
                        SizedBox(height: 6),
                        Text('Rasm qo\'shish', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
            ),
          ),
          if (_selectedImage != null) ...[
            SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => setState(() => _selectedImage = null),
              icon: Icon(Icons.delete, size: 18, color: Colors.red),
              label: Text('O\'chirish', style: TextStyle(color: Colors.red)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 24 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person, color: Color(0xFFFFA000), size: isTablet ? 24 : 22),
              SizedBox(width: 8),
              Text('Mijoz ma\'lumotlari', style: TextStyle(fontSize: isTablet ? 20 : 18, fontWeight: FontWeight.w600)),
            ],
          ),
          SizedBox(height: 20),
          _buildField(_nameController, 'To\'liq ism', Icons.person_outline, true, isTablet),
          SizedBox(height: 14),
          _buildField(_phoneController, 'Telefon', Icons.phone_outlined, true, isTablet, TextInputType.phone),
          SizedBox(height: 14),
          _buildField(_emailController, 'Email', Icons.email_outlined, false, isTablet, TextInputType.emailAddress),
          SizedBox(height: 14),
          _buildField(_passportController, 'Passport', Icons.credit_card_outlined, true, isTablet),
          SizedBox(height: 14),
          _buildField(_addressController, 'Manzil', Icons.location_on_outlined, true, isTablet, TextInputType.text, 2),
          SizedBox(height: 14),
          _buildDateField(isTablet),
          SizedBox(height: 14),
          _buildField(_noteController, 'Izoh', Icons.note_outlined, false, isTablet, TextInputType.text, 3),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon, bool required, bool isTablet, [TextInputType? type, int lines = 1]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label + (required ? ' *' : ''),
          style: TextStyle(fontSize: isTablet ? 15 : 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),
        ),
        SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: type,
          maxLines: lines,
          style: TextStyle(fontSize: isTablet ? 15 : 14),
          decoration: InputDecoration(
            hintText: 'Kiriting...',
            prefixIcon: Icon(icon, color: Color(0xFFFFA000), size: isTablet ? 22 : 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Color(0xFFFFA000), width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: isTablet ? 14 : 12),
          ),
          validator: required ? (val) {
            if (val?.trim().isEmpty ?? true) return '$label ni kiriting';
            if (label == 'Email' && val!.isNotEmpty && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val)) {
              return 'To\'g\'ri email kiriting';
            }
            return null;
          } : null,
        ),
      ],
    );
  }

  Widget _buildDateField(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sana va vaqt *',
          style: TextStyle(fontSize: isTablet ? 15 : 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),
        ),
        SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _registerDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _registerDate = DateTime(date.year, date.month, date.day, _registerDate.hour, _registerDate.minute));
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(isTablet ? 14 : 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[50],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, color: Color(0xFFFFA000), size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_registerDate.day.toString().padLeft(2, '0')}.${_registerDate.month.toString().padLeft(2, '0')}.${_registerDate.year}',
                          style: TextStyle(fontSize: isTablet ? 14 : 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () async {
                  final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_registerDate));
                  if (time != null) {
                    setState(() => _registerDate = DateTime(_registerDate.year, _registerDate.month, _registerDate.day, time.hour, time.minute));
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(isTablet ? 14 : 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[50],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.access_time, color: Color(0xFFFFA000), size: 20),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${_registerDate.hour.toString().padLeft(2, '0')}:${_registerDate.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(fontSize: isTablet ? 14 : 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => _registerDate = DateTime.now()),
              child: Container(
                padding: EdgeInsets.all(isTablet ? 14 : 12),
                decoration: BoxDecoration(
                  color: Color(0xFFFFA000),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.refresh, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSaveButton(bool isTablet) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveMijoz,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isLoading ? Colors.grey : Color(0xFFFFA000),
          padding: EdgeInsets.symmetric(vertical: isTablet ? 18 : 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_isLoading) Icon(Icons.check, size: isTablet ? 22 : 20, color: Colors.white),
            SizedBox(width: 8),
            Text(
              _isLoading ? 'Saqlanmoqda...' : 'Mijozni saqlash',
              style: TextStyle(fontSize: isTablet ? 18 : 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 80);
      if (image != null) setState(() => _selectedImage = File(image.path));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Rasm yuklashda xatolik'), backgroundColor: Colors.red),
      );
    }
  }

  Future<bool> _sendDataToAPI(Map<String, String> data) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse("https://d190.vips.uz/api-in/4/49/511"));
      request.headers['VIPS-API-Key'] = "DDrT009&3#1";
      request.fields.addAll(data);
      
      if (_selectedImage != null) {
        request.files.add(await http.MultipartFile.fromPath('photo', _selectedImage!.path));
      }
      
      var response = await http.Response.fromStream(await request.send());
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  void _saveMijoz() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final data = {
        'fullname': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'passportnum': _passportController.text.trim(),
        'address': _addressController.text.trim(),
        'note': _noteController.text.trim(),
        'registerdate': _registerDate.toIso8601String(),
      };

      bool success = await _sendDataToAPI(data);
      setState(() => _isLoading = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text('Mijoz muvaffaqiyatli saqlandi!')),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        
        await Future.delayed(Duration(milliseconds: 500));
       Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilePage()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text('Xatolik yuz berdi')),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }
}