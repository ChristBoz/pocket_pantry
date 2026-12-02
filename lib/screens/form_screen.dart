import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../services/barcode_service.dart';

class FormScreen extends StatefulWidget {
  final FoodItem? item;

  const FormScreen({super.key, this.item});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final barcodeController = TextEditingController();

  DateTime? expiryDate;
  String unit = 'pcs';

  // Barcode lookup state
  bool isLookingUp = false;
  String? lookupMessage;
  bool lookupFound = false;

  // Same height for text fields and buttons so rows line up
  static const double controlHeight = 56;
  static const double gap = 20;

  @override
  void initState() {
    super.initState();

    if (widget.item != null) {
      nameController.text = widget.item!.name;

      quantityController.text =
          widget.item!.quantity.toString();

      barcodeController.text =
          widget.item!.barcode ?? '';

      expiryDate = widget.item!.expiryDate;
      unit = widget.item!.unit;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    barcodeController.dispose();

    super.dispose();
  }

  Future<void> selectDate() async {
    DateTime now = DateTime.now();

    DateTime today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    DateTime firstDate = widget.item == null
        ? today
        : DateTime(1900);

    DateTime initialDate = expiryDate ?? today;

    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }

    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (selectedDate != null && mounted) {
      setState(() {
        expiryDate = selectedDate;
      });
    }
  }

  // Call Open Food Facts and fill the name with product_name
  Future<void> lookupBarcode() async {
    String barcode = barcodeController.text.trim();

    if (barcode.isEmpty) {
      setState(() {
        lookupMessage = 'Enter a barcode first';
        lookupFound = false;
      });
      return;
    }

    setState(() {
      isLookingUp = true;
      lookupMessage = null;
    });

    String message;
    bool found = false;

    try {
      String name = await BarcodeService.lookup(barcode);

      // Keep the name within the 40 character limit
      if (name.length > 40) {
        name = name.substring(0, 40);
      }

      nameController.text = name;
      message = 'Found: $name';
      found = true;
    } on BarcodeNotFoundException {
      message = BarcodeService.notFoundMessage;
    } catch (e) {
      message = BarcodeService.noConnectionMessage;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isLookingUp = false;
      lookupMessage = message;
      lookupFound = found;
    });
  }

  void saveItem() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    FoodItem item = FoodItem(
      id: widget.item?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: nameController.text.trim(),
      expiryDate: expiryDate!,
      quantity: int.parse(quantityController.text.trim()),
      unit: unit,
      barcode: barcodeController.text.trim().isEmpty
          ? null
          : barcodeController.text.trim(),
    );

    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.item == null ? 'Add Item' : 'Edit Item',
        ),
      ),

      body: Form(
        key: formKey,

        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),

          children: [
            // Product name
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Product name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }

                if (value.trim().length > 40) {
                  return 'Maximum 40 characters';
                }

                return null;
              },
            ),

            const SizedBox(height: gap),

            // Barcode + Look up button
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: barcodeController,
                    decoration: const InputDecoration(
                      labelText: 'Barcode (optional)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),

                const SizedBox(width: 12),

                // Disabled while the request is running
                SizedBox(
                  height: controlHeight,
                  width: 110,
                  child: ElevatedButton(
                    onPressed: isLookingUp ? null : lookupBarcode,
                    style: ElevatedButton.styleFrom(
                      shape: buttonShape,
                    ),
                    child: isLookingUp
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Look up'),
                  ),
                ),
              ],
            ),

            if (lookupMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 4),
                child: Text(
                  lookupMessage!,
                  style: TextStyle(
                    color: lookupFound ? Colors.green : Colors.red,
                  ),
                ),
              ),

            const SizedBox(height: gap),

            // Expiry date
            FormField<DateTime>(
              initialValue: expiryDate,

              validator: (value) {
                if (expiryDate == null) {
                  return 'Select an expiry date';
                }

                DateTime now = DateTime.now();

                DateTime today = DateTime(
                  now.year,
                  now.month,
                  now.day,
                );

                if (widget.item == null &&
                    expiryDate!.isBefore(today)) {
                  return 'Date cannot be in the past';
                }

                return null;
              },

              builder: (field) {
                return Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,

                  children: [
                    SizedBox(
                      height: controlHeight,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await selectDate();

                          if (field.mounted) {
                            field.didChange(expiryDate);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          shape: buttonShape,
                          side: field.hasError
                              ? const BorderSide(color: Colors.red)
                              : null,
                        ),
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text(
                          expiryDate == null
                              ? 'Select expiry date'
                              : 'Expires ${expiryDate!.day}/'
                                '${expiryDate!.month}/'
                                '${expiryDate!.year}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),

                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 4),
                        child: Text(
                          field.errorText!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),

            const SizedBox(height: gap),

            // Quantity + Unit side by side
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,

                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),

                    validator: (value) {
                      String text = value?.trim() ?? '';
                      int? quantity = int.tryParse(text);

                      if (!RegExp(r'^[0-9]+$').hasMatch(text) ||
                          quantity == null ||
                          quantity <= 0) {
                        return 'Enter a positive whole number';
                      }

                      return null;
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: unit,

                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(),
                    ),

                    items: const [
                      DropdownMenuItem(
                        value: 'pcs',
                        child: Text('pcs'),
                      ),
                      DropdownMenuItem(
                        value: 'kg',
                        child: Text('kg'),
                      ),
                      DropdownMenuItem(
                        value: 'L',
                        child: Text('L'),
                      ),
                    ],

                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          unit = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Save button
            SizedBox(
              height: controlHeight,
              child: ElevatedButton(
                onPressed: saveItem,
                style: ElevatedButton.styleFrom(
                  shape: buttonShape,
                  backgroundColor:
                      Theme.of(context).colorScheme.primary,
                  foregroundColor:
                      Theme.of(context).colorScheme.onPrimary,
                ),
                child: const Text(
                  'Save Item',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
