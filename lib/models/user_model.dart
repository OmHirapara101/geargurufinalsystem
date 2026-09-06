class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'Admin', 'Technician', 'User'
  final String? phone;
  final String? department;
  final String? employeeId;
  final String? joinedDate;
  final String? supervisor;
  final String? shift;
  final String? bio;
  final List<String>? skills;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.department,
    this.employeeId,
    this.joinedDate,
    this.supervisor,
    this.shift,
    this.bio,
    this.skills,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'User',
      phone: map['phone'],
      department: map['department'],
      employeeId: map['employeeId'],
      joinedDate: map['joinedDate'],
      supervisor: map['supervisor'],
      shift: map['shift'],
      bio: map['bio'],
      skills: map['skills'] != null ? List<String>.from(map['skills']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'department': department,
      'employeeId': employeeId,
      'joinedDate': joinedDate,
      'supervisor': supervisor,
      'shift': shift,
      'bio': bio,
      'skills': skills,
    };
  }
}
