import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onConsume;
  final VoidCallback? onLongPress;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onConsume,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final daysUntilExpiry = product.daysUntilExpiry;
    final isExpired = product.isExpired;
    final isExpiringSoon = product.isExpiringSoon;

    Color statusColor;
    String statusText;

    if (isExpired) {
      statusColor = const Color(0xFFEF4444); // Red 500
      statusText = 'EXPIRED';
    } else if (isExpiringSoon) {
      statusColor = const Color(0xFFEF4444); // Red for expiring soon too!
      statusText = daysUntilExpiry == 0 ? '⚠️ Expires TODAY!' : '⚠️ Expires in $daysUntilExpiry days';
    } else {
      statusColor = const Color(0xFF10B981); // Emerald 500
      statusText = '$daysUntilExpiry days left';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: (isExpired || isExpiringSoon) 
            ? Border.all(color: statusColor.withOpacity(0.5), width: 2)
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Product Image with Status Border
                Hero(
                  tag: 'product_${product.id}',
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: statusColor.withOpacity(0.5), width: 2),
                      image: product.imagePath != null && File(product.imagePath!).existsSync()
                          ? DecorationImage(
                              image: FileImage(File(product.imagePath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    ),
                    child: product.imagePath == null || !File(product.imagePath!).existsSync()
                        ? Icon(Icons.image_not_supported_rounded, color: Colors.grey[400])
                        : null,
                  ),
                ),
                const SizedBox(width: 16),

                // Product Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Expires: ${DateFormat('MMM dd, yyyy').format(product.expiryDate)}',
                        style: TextStyle(
                          fontSize: 13,
                          // RED color for expiring/expired items
                          color: (isExpired || isExpiringSoon) 
                              ? const Color(0xFFEF4444) // RED
                              : (isDark ? Colors.white60 : const Color(0xFF64748B)),
                          fontWeight: (isExpired || isExpiringSoon) ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                       const SizedBox(height: 6),
                       // Status Pill
                       Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Arrow or Consumed Check
                if (product.isConsumed)
                  const Icon(Icons.check_circle, color: Color(0xFF10B981))
                else
                  IconButton(
                    icon: Icon(Icons.check_circle_outline, color: isDark ? Colors.white24 : const Color(0xFFCBD5E1)),
                    onPressed: onConsume,
                  ),
                Icon(Icons.chevron_right_rounded, color: isDark ? Colors.white24 : Colors.grey[300]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
