import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import 'camera_screen.dart';
import 'result_screen.dart';

class ProductFormScreen extends StatefulWidget {
  final String category;
  final String? autoFilledName;
  final String? barcode;

  const ProductFormScreen({
    super.key,
    required this.category,
    this.autoFilledName,
    this.barcode,
    this.initialExpiryDate,
    this.initialPrice,
  });

  final DateTime? initialExpiryDate;
  final double? initialPrice;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime? _selectedDate;
  String? _expiryImagePath;

  @override
  void initState() {
    super.initState();
    if (widget.autoFilledName != null) {
      _nameController.text = widget.autoFilledName!;
    }
    if (widget.initialExpiryDate != null) {
      _selectedDate = widget.initialExpiryDate;
    }
    if (widget.initialPrice != null) {
      _priceController.text = widget.initialPrice!.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _takeExpiryDatePhoto() async {
    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(category: widget.category),
      ),
    );

    if (imagePath != null && mounted) {
      // Navigate to ResultScreen to extract date
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            imagePath: imagePath,
            category: widget.category,
            autoFilledName: _nameController.text.isEmpty ? null : _nameController.text,
          ),
        ),
      );

      // If coming back with a complete product, just go back
      if (result == true && mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _selectDateManually() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _saveProduct() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter product name')),
      );
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add expiry date')),
      );
      return;
    }

    final product = Product(
      name:_nameController.text.trim(),
      expiryDate: _selectedDate!,
      category: widget.category,
      price: _priceController.text.isNotEmpty ? double.tryParse(_priceController.text) : null,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    await context.read<ProductRepository>().addProduct(product);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Product added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Product'),
        actions: [
          TextButton.icon(
            onPressed: _selectedDate != null ? _saveProduct : null,
            icon: const Icon(Icons.check, color: Colors.white),
            label: const Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Barcode Info (if scanned)
            if (widget.barcode != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.qr_code, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Barcode Scanned',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            widget.barcode!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Product Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Product Name *',
                hintText: 'e.g., Milk, Bread, Medicine',
                prefixIcon: const Icon(Icons.shopping_bag),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 20),

            // Expiry Date Section
            const Text(
              'Expiry Date *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // Show selected date or buttons to add
            if (_selectedDate == null) ...[
              // Option 1: Take Photo
              ElevatedButton.icon(
                onPressed: _takeExpiryDatePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo of Expiry Date'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Divider
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'OR',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 12),

              // Option 2: Select Manually
              OutlinedButton.icon(
                onPressed: _selectDateManually,
                icon: const Icon(Icons.calendar_today),
                label: const Text('Select Date Manually'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ] else ...[
              // Show selected date
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Expiry Date Set',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMMM dd, yyyy').format(_selectedDate!),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedDate = null;
                        });
                      },
                      icon: const Icon(Icons.edit, color: Colors.green),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Price (Optional)
            TextField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: 'Price (Optional)',
                hintText: 'e.g., 150',
                prefixIcon: const Icon(Icons.currency_rupee),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                helperText: 'Enter price for better tracking',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            // Notes (Optional)
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'e.g., Store in refrigerator',
                prefixIcon: const Icon(Icons.note),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton.icon(
              onPressed: _selectedDate != null ? _saveProduct : null,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Save Product'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Help Text
            if (_selectedDate == null)
              Center(
                child: Text(
                  'Please add expiry date to save product',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
