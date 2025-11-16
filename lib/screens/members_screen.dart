// lib/screens/members_screen.dart

import 'package:flutter/material.dart';
import '../models/member.dart';
import '../services/member_service.dart';
import 'add_member_screen.dart'; // سننشئ هذه الشاشة لاحقاً

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  late Future<List<Member>> futureMembers;
  final MemberService memberService = MemberService();

  @override
  void initState() {
    super.initState();
    futureMembers = memberService.fetchMembers();
  }

  // وظيفة لتحديث القائمة بعد إضافة/حذف
  void _refreshMemberList() {
    setState(() {
      futureMembers = memberService.fetchMembers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏋️ إدارة أعضاء النادي', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueGrey,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshMemberList,
          ),
        ],
      ),
      body: FutureBuilder<List<Member>>(
        future: futureMembers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('❌ خطأ في الاتصال بالـ API: ${snapshot.error}', textAlign: TextAlign.center));
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final member = snapshot.data![index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: member.membershipType == 'Gold' ? Colors.amber : Colors.blue,
                      child: Text(member.name[0], style: const TextStyle(color: Colors.white)),
                    ),
                    title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('📞 ${member.phone} | إنتهاء: ${member.expiryDate.toString().split(' ')[0]}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        try {
                          await memberService.deleteMember(member.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('تم حذف ${member.name}')),
                          );
                          _refreshMemberList(); // تحديث القائمة بعد الحذف
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('فشل الحذف: $e')),
                          );
                        }
                      },
                    ),
                    // يمكنك إضافة onTap لعرض تفاصيل العضو أو تعديله
                  ),
                );
              },
            );
          }
          return const Center(child: Text('لا يوجد أعضاء مسجلين حالياً.'));
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('إضافة عضو'),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMemberScreen()),
          );
          if (result == true) {
            _refreshMemberList(); // تحديث القائمة إذا تم الإضافة بنجاح
          }
        },
        backgroundColor: Colors.teal,
      ),
    );
  }
}