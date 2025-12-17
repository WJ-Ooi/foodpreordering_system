import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/user.dart';
import '../models/menu_item.dart';
import 'menu_item_detail_screen.dart';

class MenuScreen extends StatelessWidget {
  final User user;
  const MenuScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    // Group menu items by category
    final Map<String, List<MenuItem>> categorized = {};
    for (var item in DummyData.menuItems) {
      categorized[item.category] = (categorized[item.category] ?? [])..add(item);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: categorized.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.key, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: entry.value.length,
              itemBuilder: (_, index) {
                final item = entry.value[index];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => MenuItemDetailScreen(menuItem: item)),
                  ),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: Image.network(item.imageUrl, fit: BoxFit.cover)),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('\$${item.price.toStringAsFixed(2)}'),
                              if (item.tag != null)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                                  child: Text(item.tag!, style: const TextStyle(color: Colors.white, fontSize: 12)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        );
      }).toList(),
    );
  }
}
