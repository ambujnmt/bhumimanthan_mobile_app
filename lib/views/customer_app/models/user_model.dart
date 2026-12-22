class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? profileImage;
  final bool termsAccepted;
  final bool isVerified;
  final String status;

  /// Public id shown to the user, such as "SEL1009".
  final String? memberId;

  /// Role given by the admin to a seller or broker. Their dashboard stays
  /// locked until it is set.
  final dynamic adminRoleId;
  final dynamic adminRole;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.termsAccepted,
    required this.isVerified,
    required this.status,
    this.profileImage,
    this.memberId,
    this.adminRoleId,
    this.adminRole,
  });

  /// Same rule as the website: a super admin always has a dashboard, a seller
  /// or broker only once the admin has assigned them a role.
  bool get hasDashboardAccess =>
      role == 'super_admin' || (_isFilled(adminRoleId) || _isFilled(adminRole));

  static bool _isFilled(dynamic value) =>
      value != null && value != false && value != 0 && '$value'.isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? '',
      termsAccepted: json['terms_accepted'] ?? false,
      isVerified: json['is_verified'] ?? false,
      status: json['status'] ?? '',
      profileImage: json['profile_image'],
      memberId: json['member_id']?.toString(),
      adminRoleId: json['admin_role_id'],
      adminRole: json['admin_role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'terms_accepted': termsAccepted,
      'is_verified': isVerified,
      'status': status,
      'profile_image': profileImage,
      'member_id': memberId,
      'admin_role_id': adminRoleId,
      'admin_role': adminRole,
    };
  }
}
