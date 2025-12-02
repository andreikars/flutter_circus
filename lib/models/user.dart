class User {
  final int? userId;
  final String username;
  final String role;

  User({
    this.userId,
    required this.username,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'],
      username: json['username'] ?? '',
      role: json['role'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'role': role,
    };
  }

  bool get isChief => role == 'ROLE_CHIEF';
  bool get isClient => role == 'ROLE_CLIENT';
  bool get isEmployee => role == 'ROLE_EMPLOYEE';
}

