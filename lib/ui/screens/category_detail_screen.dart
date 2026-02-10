import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expscanner/data/repositories/product_repository.dart';
import 'package:expscanner/ui/screens/camera_screen.dart';
import 'package:expscanner/data/models/product.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:expscanner/utils/image_cropper_util.dart';
import 'package:expscanner/ui/screens/barcode_scanner_screen.dart';
import 'package:expscanner/ui/screens/product_detail_screen.dart';
import 'package:expscanner/ui/widgets/product_card.dart';
import 'package:expscanner/ui/screens/ai_photo_scanner_screen.dart';
import 'package:expscanner/ui/screens/integrated_scanner_screen.dart';
import 'package:expscanner/ui/screens/medicine_schedule_screen.dart';

class CategoryDetailScreen extends StatefulWidget {
  final String title;
  final String category;
  final IconData icon;
  final Color color;

  const CategoryDetailScreen({
    super.key,
    required this.title,
    required this.category,
    required this.icon,
    required this.color,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  bool _isSelectionMode = false;
  final Set<String> _selectedItems = {};

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      _selectedItems.clear();
    });
  }

  void _toggleItemSelection(String productId) {
    setState(() {
      if (_selectedItems.contains(productId)) {
        _selectedItems.remove(productId);
        if (_selectedItems.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedItems.add(productId);
      }
    });
  }

  Future<void> _deleteSelectedItems() async {
    final count = _selectedItems.length;
    if (count == 0) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Items'),
        content: Text('Are you sure you want to delete $count selected items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final repo = context.read<ProductRepository>();
      // Create a copy of the list to iterate over
      final itemsToDelete = List<String>.from(_selectedItems);
      
      for (final id in itemsToDelete) {
        await repo.deleteProduct(id);
      }

      if (mounted) {
        setState(() {
          _isSelectionMode = false;
          _selectedItems.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$count items deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode 
          ? Text('${_selectedItems.length} Selected') 
          : Text(widget.title),
        backgroundColor: _isSelectionMode ? widget.color.withOpacity(0.1) : Colors.transparent,
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _toggleSelectionMode,
              )
            : const BackButton(),
        actions: [
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteSelectedItems,
            )
          else
            IconButton(
              icon: const Icon(Icons.checklist),
              tooltip: 'Select Items',
              onPressed: _toggleSelectionMode,
            ),
        ],
      ),
      body: Consumer<ProductRepository>(
        builder: (context, repo, child) {
          final products = repo.productsByExpiry.where((p) => p.category == widget.category).toList();
          
          return Column(
            children: [
              // Only show the vegetable add section if NOT in selection mode
              if (widget.category == 'grocery' && !_isSelectionMode) 
                _buildVegetableSection(context),
              
              // Separate Scan Buttons
              if (!_isSelectionMode)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // AI Photo Scanner for Grocery (Vegetables)
                      if (widget.category == 'grocery')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context, 
                              MaterialPageRoute(builder: (context) => AIPhotoScannerScreen(category: widget.category))
                            ),
                            icon: const Icon(Icons.psychology),
                            label: const Text('🤖 AI Scan (Vegetables/Fruits)'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 54),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ),
                      
                      // Medicine Schedule Button
                      if (widget.category == 'medicine')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context, 
                              MaterialPageRoute(builder: (context) => const MedicineScheduleScreen())
                            ),
                            icon: const Icon(Icons.alarm),
                            label: const Text('💊 Medicine Schedule & Reminders'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEC4899),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 54),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ),

                      // AI Medicine Scan
                      if (widget.category == 'medicine') 
                         Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context, 
                              MaterialPageRoute(builder: (context) => const AIPhotoScannerScreen(category: 'medicine'))
                            ),
                            icon: const Icon(Icons.document_scanner),
                            label: const Text('🔍 Identify Medicine (Use & Warnings)'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B5CF6),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 54),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ),
                      
                      // Unified Scanner Button (Barcode -> Expiry)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6366F1).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context, 
                            MaterialPageRoute(builder: (context) => IntegratedScannerScreen(category: widget.category))
                          ),
                          icon: const Icon(Icons.qr_code_scanner_rounded, size: 28),
                          label: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Scan Product',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Barcode + Expiry Date',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.transparent,
                            minimumSize: const Size(double.infinity, 80),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              
              Expanded(
                child: products.isEmpty 
                  ? Center(child: Text('No items in ${widget.title}'))
                  : ListView.builder(
                      itemCount: products.length,
                      padding: const EdgeInsets.only(bottom: 100), // Space for fab if needed
                      itemBuilder: (context, index) {
                        final product = products[index];
                        final isSelected = _selectedItems.contains(product.id);

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                          child: _isSelectionMode
                              ? _buildSelectableTile(product, isSelected)
                              : ProductCard(
                                  product: product,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ProductDetailScreen(product: product),
                                      ),
                                    );
                                  },
                                  onLongPress: () {
                                    _toggleSelectionMode();
                                    _toggleItemSelection(product.id!);
                                  },
                                  onConsume: () async {
                                    if (product.id != null) {
                                      await repo.consumeProduct(product.id!);
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Product marked as consumed!'),
                                            backgroundColor: Color(0xFF10B981),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                        );
                      },
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildVegetableSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 0,
        color: Colors.green.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: () => _openVegetableFlow(context),
          borderRadius: BorderRadius.circular(16),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.eco_outlined, color: Colors.green, size: 32),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vegetables Section', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Text('Take a photo and set manual expiry', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                Icon(Icons.camera_alt, color: Colors.green),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openVegetableFlow(BuildContext context) async {
    final picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    
    if (photo != null && context.mounted) {
      // Crop the image
      final croppedPath = await ImageCropperUtil.cropImage(photo.path);
      
      if (croppedPath != null && context.mounted) {
        // Show manual entry dialog
        _showVegetableDialog(context, croppedPath);
      }
    }
  }

  void _showVegetableDialog(BuildContext context, String imagePath) {
    String veggieName = '';
    DateTime selectedDate = DateTime.now().add(const Duration(days: 5));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Vegetable'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.file(File(imagePath), height: 100),
              TextField(
                decoration: const InputDecoration(labelText: 'Vegetable Name'),
                onChanged: (val) => veggieName = val,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Expiry Date:'),
                  TextButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) setState(() => selectedDate = date);
                    },
                    child: Text(selectedDate.toString().split(' ')[0]),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (veggieName.isEmpty) return;
                final product = Product(
                  name: veggieName,
                  expiryDate: selectedDate,
                  category: 'grocery',
                  imagePath: imagePath,
                  subCategory: 'vegetable',
                );
                context.read<ProductRepository>().addProduct(product);
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectableTile(Product product, bool isSelected) {
    return InkWell(
      onTap: () => _toggleItemSelection(product.id!),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? widget.color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? Border.all(color: widget.color, width: 2) : null,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Checkbox(
            value: isSelected,
            activeColor: widget.color,
            onChanged: (val) => _toggleItemSelection(product.id!),
          ),
          title: Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            'Expires: ${product.expiryDate.toString().split(' ')[0]}',
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        ),
      ),
    );
  }
}
