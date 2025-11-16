// lib/models/member.dart

class Member {
  final int id;
  final String name;
  final String phone;
  final String? email; // ⚠️ تغيير: أضف علامة الاستفهام (؟) لجعله قابلاً للـ null
  final DateTime joinDate;
  final DateTime expiryDate;
  final String membershipType;

  Member({
    required this.id,
    required this.name,
    required this.phone,
    this.email, // ⚠️ تغيير: قم بإزالة required
    required this.joinDate,
    required this.expiryDate,
    required this.membershipType,
  });

  // دالة المصنع (Factory) لتحويل JSON إلى كائن Member
  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'],
      name: json['name'] ?? 'N/A',
      phone: json['phone'] ?? 'N/A',
      email: json['email'] as String?, // ⚠️ تأكد من cast as String?
      joinDate: DateTime.parse(json['join_date']),
      expiryDate: DateTime.parse(json['expiry_date']),
      membershipType: json['membership_type'] ?? 'Standard',
    );
  }

  // دالة لتحويل كائن Member إلى JSON لإرساله إلى API (POST/PUT)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'email': email, // سيتم إرساله كـ null إذا كان فارغاً
      'join_date': joinDate.toIso8601String().split('T')[0],
      'expiry_date': expiryDate.toIso8601String().split('T')[0],
      'membership_type': membershipType,
    };
  }
}