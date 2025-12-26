class MenuItem {
  int? id; // make nullable
  String name;
  String category;
  double price;
  String description;
  String? tag;
  String? imageUrl;

  MenuItem({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.tag,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    final map = {
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'tag': tag,
      'imagePath': imageUrl,
    };
    if (id != null) map['id'] = id; // only include id if not null
    return map;
  }

  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      price: map['price'],
      description: map['description'],
      tag: map['tag'],
      imageUrl: map['imagePath'],
    );
  }
}
