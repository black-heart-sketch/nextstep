import 'package:logger/logger.dart';


class User  {
  String? userId;
  String? name;
  String? username;
  String? email;
  String? role;
  String? createdAt;
  String? updatedAt;
  User({
    required this.userId,
    this.email,
    this.role,
    this.name,
    this.username,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    Logger logger=Logger();
    logger.e(json);
    return User(
      userId: json['uid'].toString(),
      email: json['email'],
      role: json['role'],
      name: json['name'],
      username: json['username'],
      // createdAt: json['createdAt'].toString(),
      // updatedAt: json['updatedAt'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,

      'email': email,

      'name': name,
      'role': role,
      'username': username,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
