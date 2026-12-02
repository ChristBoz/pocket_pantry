import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../services/storage_service.dart';
import 'form_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FoodItem> items = [];
  bool isLoading = true;

  // Load saved items when the screen opens
  @override
  void initState() {
    super.initState();
    loadItems();
  }

  // Retrieve items from local storage
  Future<void> loadItems() async {
    List<FoodItem> savedItems =
        await StorageService.loadItems();

    if (!mounted) {
      return;
    }

    setState(() {
      items = savedItems;
      isLoading = false;
    });
  }

  // Return the appropriate status color
  Color getStatusColor(String status) {
    if (status == 'Expired') {
      return Colors.red;
    } else if (status == 'Soon') {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  // Add a new food item
  Future<void> addItem() async {
    FoodItem? newItem = await Navigator.push<FoodItem>(
      context,
      MaterialPageRoute(
        builder: (context) => const FormScreen(),
      ),
    );

    if (newItem != null && mounted) {
      setState(() {
        items.add(newItem);
      });

      await StorageService.saveItems(items);
    }
  }

  // Open the details of an existing item
  Future<void> openDetails(FoodItem item) async {
    Object? result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(item: item),
      ),
    );

    if (!mounted) {
      return;
    }

    // Delete the item
    if (result == 'delete') {
      setState(() {
        items.removeWhere(
          (food) => food.id == item.id,
        );
      });

      await StorageService.saveItems(items);
    }

    // Update the edited item
    else if (result is FoodItem) {
      setState(() {
        int index = items.indexWhere(
          (food) => food.id == result.id,
        );

        if (index != -1) {
          items[index] = result;
        }
      });

      await StorageService.saveItems(items);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort items alphabetically
    items.sort(FoodItem.compare);

    return Scaffold(
      appBar: AppBar(
        title: Text('PocketPantry (${items.length})'),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : items.isEmpty
              ? const Center(
                  child: Text('Your pantry is empty'),
                )
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    FoodItem item = items[index];

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        onTap: () => openDetails(item),

                        title: Text(item.name),

                        subtitle: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.status,
                              style: TextStyle(
                                color: getStatusColor(
                                  item.status,
                                ),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(item.daysText),
                          ],
                        ),

                        trailing: Text(
                          '${item.quantity} ${item.unit}',
                        ),
                      ),
                    );
                  },
                ),

      floatingActionButton: FloatingActionButton(
        onPressed: isLoading ? null : addItem,
        child: const Icon(Icons.add),
      ),
    );
  }
}