import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../database_helper.dart';
import '../models/menu_item.dart';

class VendorAddUpdateMenuScreen extends StatefulWidget {
  final MenuItem? menuItem;
  const VendorAddUpdateMenuScreen({super.key, this.menuItem});

  @override
  State<VendorAddUpdateMenuScreen> createState() => _VendorAddUpdateMenuScreenState();
}

class _VendorAddUpdateMenuScreenState extends State<VendorAddUpdateMenuScreen> {
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagController = TextEditingController();
  String? imagePath;

  @override
  void initState() {
    super.initState();
    if (widget.menuItem != null) {
      _nameController.text = widget.menuItem!.name;
      _categoryController.text = widget.menuItem!.category;
      _priceController.text = widget.menuItem!.price.toString();
      _descriptionController.text = widget.menuItem!.description;
      _tagController.text = widget.menuItem!.tag ?? '';
      imagePath = widget.menuItem!.imageUrl;
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => imagePath = pickedFile.path);
    }
  }

  void saveMenuItem() async {
  final name = _nameController.text.trim();
  final category = _categoryController.text.trim();
  final price = double.tryParse(_priceController.text.trim()) ?? 0;
  final description = _descriptionController.text.trim();
  final tag = _tagController.text.trim().isEmpty ? null : _tagController.text.trim();

  if (name.isEmpty || category.isEmpty || price <= 0 || description.isEmpty || imagePath == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please fill all fields and pick an image')),
    );
    return;
  }

  final db = DatabaseHelper();

  if (widget.menuItem != null) {
    // Update existing menu item
    final updatedItem = widget.menuItem!
      ..name = name
      ..category = category
      ..price = price
      ..description = description
      ..tag = tag
      ..imageUrl = imagePath;

    await db.updateMenuItem(updatedItem);
  } else {
    // Add new menu item
    final newItem = MenuItem(
      // id must be null to allow AUTOINCREMENT
      id: null,  
      name: name,
      category: category,
      price: price,
      description: description,
      tag: tag,
      imageUrl: imagePath,
    );

    await db.insertMenuItem(newItem);
  }

  Navigator.pop(context, true); // return true to refresh list
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.menuItem != null ? 'Update Menu Item' : 'Add Menu Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                color: Colors.grey[300],
                child: imagePath == null
                    ? const Icon(Icons.add_a_photo, size: 50, color: Colors.grey)
                    : Image.file(File(imagePath!), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 10),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 10),
            TextField(controller: _categoryController, decoration: const InputDecoration(labelText: 'Category')),
            const SizedBox(height: 10),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 10),
            TextField(controller: _tagController, decoration: const InputDecoration(labelText: 'Tag (Optional)')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: saveMenuItem, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
