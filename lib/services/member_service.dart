// lib/services/member_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/member.dart';

// ⚠️ هام: استخدم عنوان IP الصحيح (جهاز فعلي) ومنفذ Laravel
const String _baseUrl = 'http://192.168.1.165:8000/api/members';

class MemberService {
  // 1. جلب جميع الأعضاء (GET)
  Future<List<Member>> fetchMembers() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((member) => Member.fromJson(member)).toList();
    } else {
      throw Exception('فشل في جلب الأعضاء. الحالة: ${response.statusCode}');
    }
  }

  // 2. إنشاء عضو جديد (POST)
// 2. إنشاء عضو جديد (POST)
  Future<Member> createMember(Member member) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(member.toJson()),
    );

    if (response.statusCode == 201) {
      // 201 Created - نجاح
      return Member.fromJson(jsonDecode(response.body));
    } else {
      // ⚠️ منطق عرض الخطأ الخام:
      String rawResponse = response.body;
      String statusCode = response.statusCode.toString();

      // نرفع استثناء جديد يحتوي على رمز الحالة ونص الاستجابة الخام
      // هذا سيكشف عن رسالة الخطأ الدقيقة أو أي خطأ HTML/PHP
      throw Exception('فشل في إنشاء العضو. رمز الحالة: $statusCode. نص الاستجابة: $rawResponse');
    }
  }

  // 3. حذف عضو (DELETE)
  Future<void> deleteMember(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$id'),
    );

    if (response.statusCode != 204) {
      // 204 No Content تعني نجاح الحذف
      throw Exception('فشل في حذف العضو. الحالة: ${response.statusCode}');
    }
  }
}