import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expscanner/data/repositories/product_repository.dart';
import 'package:expscanner/ui/widgets/product_card.dart';
import 'package:expscanner/data/models/product.dart';
import 'package:intl/intl.dart';
import 'dart:io';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('History & Archives'),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Colors.blue,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(
                icon: Icon(Icons.recommend),
                text: 'Consumed',
              ),
              Tab(
                icon: Icon(Icons.warning_amber_rounded),
                text: 'Expired',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildConsumedList(context),
            _buildExpiredList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildConsumedList(BuildContext context) {
    return Consumer<ProductRepository>(
      builder: (context, repo, child) {
        final consumed = repo.consumedProducts;
        
        if (consumed.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text(
                  'No consumed items yet',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: consumed.length,
          itemBuilder: (context, index) {
            final product = consumed[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    image: product.imagePath != null 
                      ? DecorationImage(
                          image: FileImage(File(product.imagePath!)), 
                          fit: BoxFit.cover
                        )
                      : null,
                  ),
                  child: product.imagePath == null 
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                ),
                title: Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, decoration: TextDecoration.lineThrough, color: Colors.grey),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Consumed: ${product.expiryDate.toString().split(' ')[0]} (approx)'), // Assuming scannedDate or tracking logic
                    if (product.price != null)
                      Text(
                        'Saved: \$${product.price!.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                trailing: const Icon(Icons.check_circle, color: Colors.green),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExpiredList(BuildContext context) {
    return Consumer<ProductRepository>(
      builder: (context, repo, child) {
        final expired = repo.expiredProducts; // Already filters out consumed
        
        if (expired.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_outline, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text(
                  'No expired items! Great job!',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: expired.length,
          itemBuilder: (context, index) {
            final product = expired[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    image: product.imagePath != null 
                      ? DecorationImage(
                          image: FileImage(File(product.imagePath!)), 
                          fit: BoxFit.cover
                        )
                      : null,
                  ),
                  child: product.imagePath == null 
                    ? const Icon(Icons.warning, color: Colors.red)
                    : null,
                ),
                title: Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expired: ${DateFormat('MMM dd, yyyy').format(product.expiryDate)}',
                      style: const TextStyle(color: Colors.red),
                    ),
                    if (product.price != null)
                      Text(
                        'Wasted: \$${product.price!.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    // Start delete process
                    repo.deleteProduct(product.id!);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}


