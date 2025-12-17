class User {
  int id;
  String name;
  String email;
  String password;
  String phone;
  String address;
  String securityQuestion;
  String securityAnswer;
  String category; // Customer or Vendor or Admin

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.address,
    required this.securityQuestion,
    required this.securityAnswer,
    required this.category,
  });
}
