class MenuItem {
  int id;
  String name;
  String imageUrl;
  String category;
  double price;
  String description;
  String? tag;

  MenuItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.price,
    required this.description,
    this.tag,
  });
}
