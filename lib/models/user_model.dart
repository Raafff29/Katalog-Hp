// lib/models/user_model.dart

class UserModel {
  final int id;
  final String name;
  final String username;
  final String token;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['user']['id'],
      name: json['user']['name'],
      username: json['user']['username'],
      token: json['token'],
    );
  }
}