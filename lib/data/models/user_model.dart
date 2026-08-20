enum UserRole {
  user('Customer'),
  admin('Administrator');

  final String label;
  const UserRole(this.label);

  static UserRole fromString(String role) {
    return UserRole.values.firstWhere(
      (e) => e.name.toLowerCase() == role.toLowerCase(),
      orElse: () => UserRole.user,
    );
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String? avatarUrl;
  final UserRole role;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.address = '',
    this.avatarUrl,
    this.role = UserRole.user,
  });

  bool get isAdmin => role == UserRole.admin;

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? avatarUrl,
    UserRole? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'avatarUrl': avatarUrl,
      'role': role.name,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Shopper',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      role: UserRole.fromString(json['role'] as String? ?? 'user'),
    );
  }

  static UserModel defaultUser() {
    return const UserModel(
      id: 'usr_demo_001',
      name: 'Alex Johnson',
      email: 'alex.customer@gocart.com',
      phone: '+1 (555) 438-9921',
      address: '742 Evergreen Terrace, Springfield, OR 97477',
      role: UserRole.user,
    );
  }

  static UserModel defaultAdmin() {
    return const UserModel(
      id: 'usr_admin_001',
      name: 'GoCart Store Admin',
      email: 'admin@gocart.com',
      phone: '+1 (555) 019-2834',
      address: '100 Commerce Way, Tech District, CA 94016',
      role: UserRole.admin,
    );
  }
}
