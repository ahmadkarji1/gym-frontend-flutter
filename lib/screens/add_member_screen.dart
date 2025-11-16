// lib/screens/add_member_screen.dart

import 'package:flutter/material.dart';
import '../models/member.dart';
import '../services/member_service.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final MemberService _memberService = MemberService();

  // المتحكمات (Controllers) لحقول النموذج
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  DateTime joinDate = DateTime.now();
  DateTime expiryDate = DateTime.now().add(const Duration(days: 30));
  String? membershipType = 'شهر'; // قيمة افتراضية

  bool _isLoading = false;

  // قائمة أنواع الاشتراكات
  final List<String> _membershipTypes = ['شهر', '3 أشهر', '6 أشهر', 'سنة', 'Gold'];

  // دالة لإرسال البيانات
  Future<void> _submitMember() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final newMember = Member(
        id: 0, // ID وهمي لأننا ننتظر ID من الخادم
        name: nameController.text,
        phone: phoneController.text,
        email: emailController.text.isEmpty ? null : emailController.text,
        joinDate: joinDate,
        expiryDate: expiryDate,
        membershipType: membershipType!,
      );

      try {
        await _memberService.createMember(newMember);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ تم إضافة العضو بنجاح')),
          );
          // العودة إلى الشاشة السابقة وتمرير true لتحديث القائمة
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل الإضافة: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  // دالة لاختيار تاريخ البدء
  Future<void> _selectJoinDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: joinDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != joinDate) {
      setState(() {
        joinDate = picked;
        // تحديث تاريخ الانتهاء تلقائياً بناءً على تاريخ البدء
        expiryDate = _calculateExpiryDate(picked, membershipType!);
      });
    }
  }

  // دالة لحساب تاريخ الانتهاء
  DateTime _calculateExpiryDate(DateTime start, String type) {
    if (type.contains('شهر')) {
      int months = type == 'شهر' ? 1 : (type == '3 أشهر' ? 3 : 6);
      return DateTime(start.year, start.month + months, start.day);
    } else if (type == 'سنة') {
      return DateTime(start.year + 1, start.month, start.day);
    }
    // للحالة 'Gold' أو أي حالة افتراضية أخرى
    return start.add(const Duration(days: 30));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة عضو جديد'),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // حقل الاسم
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'الاسم الكامل', icon: Icon(Icons.person)),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال الاسم';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              // حقل الهاتف
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'رقم الهاتف', icon: Icon(Icons.phone)),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال رقم الهاتف';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              // حقل البريد الإلكتروني
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'البريد الإلكتروني (اختياري)', icon: Icon(Icons.email)),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              // اختيار نوع العضوية
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'نوع الاشتراك', icon: Icon(Icons.card_membership)),
                value: membershipType,
                items: _membershipTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    membershipType = newValue;
                    if (newValue != null) {
                      expiryDate = _calculateExpiryDate(joinDate, newValue);
                    }
                  });
                },
                validator: (value) => value == null ? 'الرجاء اختيار نوع الاشتراك' : null,
              ),
              const SizedBox(height: 20),

              // عرض واختيار تاريخ البدء
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('تاريخ البدء:'),
                subtitle: Text('${joinDate.year}/${joinDate.month}/${joinDate.day}', style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: const Icon(Icons.edit),
                onTap: () => _selectJoinDate(context),
              ),
              // عرض تاريخ الانتهاء (للقراءة فقط)
              ListTile(
                leading: const Icon(Icons.calendar_month, color: Colors.redAccent),
                title: const Text('تاريخ الانتهاء:'),
                subtitle: Text('${expiryDate.year}/${expiryDate.month}/${expiryDate.day}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 30),

              Center(
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                  onPressed: _submitMember,
                  icon: const Icon(Icons.save),
                  label: const Text('حفظ العضو الجديد', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}