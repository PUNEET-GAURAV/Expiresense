import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import 'edit_product_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final daysUntilExpiry = product.daysUntilExpiry;
    final isExpired = product.isExpired;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editProduct(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteProduct(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            if (product.imagePath != null && File(product.imagePath!).existsSync())
              Image.file(
                File(product.imagePath!),
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 250,
                    color: Colors.grey[200],
                    child: Icon(Icons.image_not_supported, size: 80, color: Colors.grey[400]),
                  );
                },
              )
            else if (product.imagePath != null)
              Container(
                width: double.infinity,
                height: 250,
                color: Colors.grey[200],
                child: Icon(Icons.image_not_supported, size: 80, color: Colors.grey[400]),
              ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 24),

                  // Status Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isExpired
                          ? Colors.red.withOpacity(0.1)
                          : product.isExpiringSoon
                              ? Colors.orange.withOpacity(0.1)
                              : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isExpired
                            ? Colors.red
                            : product.isExpiringSoon
                                ? Colors.orange
                                : Colors.green,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isExpired
                              ? Icons.error
                              : product.isExpiringSoon
                                  ? Icons.warning_amber
                                  : Icons.check_circle,
                          color: isExpired
                              ? Colors.red
                              : product.isExpiringSoon
                                  ? Colors.orange
                                  : Colors.green,
                          size: 40,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isExpired
                                    ? 'Expired'
                                    : product.isExpiringSoon
                                        ? 'Expiring Soon'
                                        : 'Fresh',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isExpired
                                      ? Colors.red
                                      : product.isExpiringSoon
                                          ? Colors.orange
                                          : Colors.green,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isExpired
                                    ? 'Expired ${daysUntilExpiry.abs()} days ago'
                                    : '$daysUntilExpiry days remaining',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Consumed Status
                  if (product.isConsumed)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.green.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 12),
                          const Text(
                            'Status: Consumed',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (product.id != null) {
                          await context.read<ProductRepository>().consumeProduct(product.id!);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Product marked as consumed!'),
                                backgroundColor: Color(0xFF10B981),
                              ),
                            );
                            Navigator.pop(context);
                          }
                        }
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Mark as Consumed'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Details
                  _buildDetailRow(
                    context,
                    'Expiry Date',
                    DateFormat('MMMM dd, yyyy').format(product.expiryDate),
                    Icons.calendar_today,
                  ),
                  if (product.price != null) ...[
                    const Divider(height: 32),
                    _buildDetailRow(
                      context,
                      'Price',
                      '₹${product.price!.toStringAsFixed(2)}',
                      Icons.currency_rupee,
                    ),
                  ],
                  const Divider(height: 32),

                  _buildDetailRow(
                    context,
                    'Category',
                    '${product.category[0].toUpperCase()}${product.category.substring(1)}${product.subCategory != null ? " (${product.subCategory})" : ""}',
                    Icons.category_outlined,
                  ),
                  const Divider(height: 32),

                  _buildDetailRow(
                    context,
                    'Scanned On',
                    DateFormat('MMMM dd, yyyy').format(product.scannedDate),
                    Icons.qr_code_scanner,
                  ),
                  const Divider(height: 32),

                  if (product.confidence > 0)
                    _buildDetailRow(
                      context,
                      'Detection Confidence',
                      '${(product.confidence * 100).toInt()}%',
                      Icons.analytics,
                    ),

                  if (product.notes != null && product.notes!.isNotEmpty) ...[
                    const Divider(height: 32),
                    _buildDetailRow(
                      context,
                      'Notes',
                      product.notes!,
                      Icons.note,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _editProduct(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProductScreen(
          productName: product.name,
          expiryDate: product.expiryDate,
          imagePath: product.imagePath,
          price: product.price,
          onSave: (name, date, price) async {
            final updatedProduct = product.copyWith(
              name: name,
              expiryDate: date,
              price: price,
            );
            await context.read<ProductRepository>().updateProduct(updatedProduct);
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Product updated')),
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _deleteProduct(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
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

    if (confirmed == true && context.mounted) {
      await context.read<ProductRepository>().deleteProduct(product.id!);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product deleted')),
        );
      }
    }
  }
}
