enum UserRole { patient, therapist, caregiver }

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final UserRole role;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    UserRole parsedRole;
    switch (json['role']?.toString().toLowerCase()) {
      case 'therapist':
        parsedRole = UserRole.therapist;
        break;
      case 'caregiver':
        parsedRole = UserRole.caregiver;
        break;
      default:
        parsedRole = UserRole.patient;
    }

    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? json['email'] ?? '',
      role: parsedRole,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role.name,
    };
  }
}
