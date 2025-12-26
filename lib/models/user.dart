class User {
  int? id;
  String name;
  String email;
  String password;
  String category;
  String phone;
  String address;
  String securityQuestion;
  String securityAnswer;
  String? imageUrl; // profile image path

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.category,
    required this.phone,
    required this.address,
    required this.securityQuestion,
    required this.securityAnswer,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'category': category,
      'phone': phone,
      'address': address,
      'securityQuestion': securityQuestion,
      'securityAnswer': securityAnswer,
      'imagePath': imageUrl,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      category: map['category'],
      phone: map['phone'],
      address: map['address'],
      securityQuestion: map['securityQuestion'],
      securityAnswer: map['securityAnswer'],
      imageUrl: map['imagePath'],
    );
  }
}
