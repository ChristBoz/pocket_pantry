import 'package:flutter/material.dart';
import '../models/food_item.dart';
import 'form_screen.dart';

class DetailScreen extends StatelessWidget {
  final FoodItem item;

  const DetailScreen({
    super.key,
    required this.item,
  });

  Color getStatusColor(String status) {
    if (status == 'Expired') {
      return Colors.red;
    } else if (status == 'Soon') {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  Future<void> editItem(BuildContext context) async {
    FoodItem? updatedItem =
        await Navigator.push<FoodItem>(
      context,
      MaterialPageRoute(
        builder: (context) => FormScreen(item: item),
      ),
    );

    if (updatedItem != null && context.mounted) {
      Navigator.pop(context, updatedItem);
    }
  }

  Future<void> deleteItem(BuildContext context) async {
    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Delete ${item.name}?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      Navigator.pop(context, 'delete');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            item.name,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            item.status,
            style: TextStyle(
              color: getStatusColor(item.status),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Expiry date: ${item.expiryDate.day}/'
            '${item.expiryDate.month}/'
            '${item.expiryDate.year}',
          ),

          const SizedBox(height: 12),

          Text('Remaining time: ${item.daysText}'),

          const SizedBox(height: 12),

          Text('Quantity: ${item.quantity} ${item.unit}'),

          const SizedBox(height: 12),

          Text('Barcode: ${item.barcode ?? "Not provided"}'),

          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: () => editItem(context),
            child: const Text('Edit'),
          ),

          const SizedBox(height: 12),

          OutlinedButton(
            onPressed: () => deleteItem(context),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}