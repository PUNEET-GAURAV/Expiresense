import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:expscanner/data/models/product.dart';
import 'package:expscanner/services/database_helper.dart';
import 'package:expscanner/services/notification_service.dart';
import 'package:expscanner/main.dart';

class ProductRepository extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Product> _products = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  // Get products sorted by expiry date
  List<Product> get productsByExpiry {
    final sorted = List<Product>.from(_products);
    sorted.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return sorted;
  }

  // Get expired products (not consumed)
  List<Product> get expiredProducts {
    return _products.where((p) => p.isExpired && !p.isConsumed).toList();
  }

  // Get consumed products
  List<Product> get consumedProducts {
    return _products.where((p) => p.isConsumed).toList();
  }

  // Get products expiring soon
  List<Product> get expiringSoonProducts {
    return _products.where((p) => p.isExpiringSoon).toList();
  }

  // Get active products (not expired)
  List<Product> get activeProducts {
    return _products.where((p) => !p.isExpired).toList();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _products = await _dbHelper.getAllProducts();
    } catch (e) {
      debugPrint('Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      // Copy image to permanent storage if it exists
      String? permanentImagePath;
      if (product.imagePath != null && product.imagePath!.isNotEmpty) {
        final file = File(product.imagePath!);
        if (await file.exists()) {
          final appDir = await getApplicationDocumentsDirectory();
          final fileName = '${DateTime.now().millisecondsSinceEpoch}_${product.name.replaceAll(' ', '_')}.jpg';
          final permanentFile = File('${appDir.path}/$fileName');
          await file.copy(permanentFile.path);
          permanentImagePath = permanentFile.path;
        }
      }
      
      // Create product with permanent image path
      final productToSave = permanentImagePath != null 
          ? product.copyWith(imagePath: permanentImagePath)
          : product;
      
      final id = await _dbHelper.insertProduct(productToSave);
      final savedProduct = productToSave.copyWith(id: id);
      
      // Schedule notification
      await NotificationService.scheduleExpiryNotification(
        product: savedProduct,
      );

      await loadProducts();
    } catch (e) {
      debugPrint('Error adding product: $e');
      rethrow;
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _dbHelper.updateProduct(product);
      
      // Reschedule notification
      if (product.id != null) {
        await NotificationService.cancelNotification(
          productId: product.id!,
        );
        
        if (!product.isConsumed) {
          await NotificationService.scheduleExpiryNotification(
            product: product,
          );
        }
      }

      await loadProducts();
    } catch (e) {
      debugPrint('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _dbHelper.deleteProduct(id);
      
      // Cancel notification
      await NotificationService.cancelNotification(
        productId: id,
      );

      await loadProducts();
    } catch (e) {
      debugPrint('Error deleting product: $e');
      rethrow;
    }
  }

  Future<void> deleteExpiredProducts() async {
    try {
      await _dbHelper.deleteExpiredProducts();
      await loadProducts();
    } catch (e) {
      debugPrint('Error deleting expired products: $e');
      rethrow;
    }
  }

  Future<void> consumeProduct(String productId) async {
    try {
      final productIndex = _products.indexWhere((p) => p.id == productId);
      if (productIndex != -1) {
        final updatedProduct = _products[productIndex].copyWith(isConsumed: true);
        await updateProduct(updatedProduct);
      }
    } catch (e) {
      debugPrint('Error consuming product: $e');
      rethrow;
    }
  }
}
