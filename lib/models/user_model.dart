class UserModel {
  final String uid, name, email, phone, role, classSection, rollNo;
  final String? profileImage, fcmToken;
  final DateTime createdAt;
  final bool isActive;

  UserModel({
    required this.uid, required this.name, required this.email,
    required this.phone, required this.role,
    required this.classSection, required this.rollNo,
    this.profileImage, this.fcmToken,
    required this.createdAt, this.isActive = true,
  });

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
    uid: m['uid'] ?? '', name: m['name'] ?? '',
    email: m['email'] ?? '', phone: m['phone'] ?? '',
    role: m['role'] ?? 'student',
    classSection: m['classSection'] ?? '',
    rollNo: m['rollNo'] ?? '',
    profileImage: m['profileImage'],
    fcmToken: m['fcmToken'],
    createdAt: (m['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    isActive: m['isActive'] ?? true,
  );

  Map<String, dynamic> toMap() => {
    'uid': uid, 'name': name, 'email': email, 'phone': phone,
    'role': role, 'classSection': classSection, 'rollNo': rollNo,
    'profileImage': profileImage, 'fcmToken': fcmToken,
    'createdAt': createdAt, 'isActive': isActive,
  };
}
