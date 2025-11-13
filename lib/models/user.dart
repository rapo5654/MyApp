class User {
  final int id;
  final String email;
  final String name;
  final String username;
  final String role;
  final String? token;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.username,
    required this.role,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      username: json['username'],
      role: json['role'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'username': username,
      'role': role,
      'token': token,
    };
  }
}