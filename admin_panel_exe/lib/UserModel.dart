class UserModel {
  final int id;
  final String email;
  final String phone;
  final int age;
  final bool gender;
  final bool isAdmin;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.phone,
    required this.age,
    required this.gender,
    required this.isAdmin,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      phone: json['phone'],
      age: json['age'],
      gender: json['gender'],
      isAdmin: json['isadmin'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
