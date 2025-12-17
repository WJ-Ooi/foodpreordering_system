import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/menu_item.dart';

class VendorAddUpdateMenuScreen extends StatefulWidget {
  final MenuItem? menuItem;
  const VendorAddUpdateMenuScreen({super.key, this.menuItem});

  @override
  State<VendorAddUpdateMenuScreen> createState() => _VendorAddUpdateMenuScreenState();
}

class _VendorAddUpdateMenuScreenState extends State<VendorAddUpdateMenuScreen> {
  final _nameController = TextEditingController();
  final _imageController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.menuItem != null) {
      _nameController.text = widget.menuItem!.name;
      _imageController.text = widget.menuItem!.imageUrl;
      _categoryController.text = widget.menuItem!.category;
      _priceController.text = widget.menuItem!.price.toString();
      _descriptionController.text = widget.menuItem!.description;
      _tagController.text = widget.menuItem!.tag ?? '';
    }
  }

  void saveMenuItem() {
    final name = _nameController.text.trim();
    final image = _imageController.text.trim();
    final category = _categoryController.text.trim();
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final description = _descriptionController.text.trim();
    final tag = _tagController.text.trim().isEmpty ? null : _tagController.text.trim();

    if (name.isEmpty || image.isEmpty || category.isEmpty || price <= 0 || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    if (widget.menuItem != null) {
      // Update existing item
      setState(() {
        widget.menuItem!
          ..name = name
          ..imageUrl = image
          ..category = category
          ..price = price
          ..description = description
          ..tag = tag;
      });
    } else {
      // Add new item
      final newItem = MenuItem(
        id: DummyData.menuItems.isEmpty ? 1 : DummyData.menuItems.last.id + 1,
        name: name,
        imageUrl: image,
        category: category,
        price: price,
        description: description,
        tag: tag,
      );
      DummyData.menuItems.add(newItem);
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menu item saved')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.menuItem != null ? 'Update Menu Item' : 'Add Menu Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 10),
            TextField(controller: _imageController, decoration: const InputDecoration(labelText: 'Image URL')),
            const SizedBox(height: 10),
            TextField(controller: _categoryController, decoration: const InputDecoration(labelText: 'Category')),
            const SizedBox(height: 10),
            TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            TextField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 10),
            TextField(controller: _tagController, decoration: const InputDecoration(labelText: 'Tag (Optional)')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: saveMenuItem, style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)), child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
