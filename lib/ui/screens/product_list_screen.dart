import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expscanner/data/repositories/product_repository.dart';
import 'package:expscanner/data/models/product.dart';
import 'package:expscanner/ui/widgets/product_card.dart';
import 'package:expscanner/ui/screens/product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  String _searchQuery = '';
  bool _sortByExpiry = true; // true = Expiry, false = Name
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Pantry'),
        actions: [
          _buildSortButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(
            child: Consumer<ProductRepository>(
              builder: (context, repository, child) {
                if (repository.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Filter and Sort local list
                final filteredProducts = repository.products.where((p) {
                  return p.name.toLowerCase().contains(_searchQuery.toLowerCase());
                }).toList();

                // Apply Sorting
                filteredProducts.sort((a, b) {
                  int cmp;
                  if (_sortByExpiry) {
                    cmp = a.expiryDate.compareTo(b.expiryDate);
                  } else {
                    cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
                  }
                  return _sortAscending ? cmp : -cmp;
                });

                if (filteredProducts.isEmpty) {
                  return _buildEmptyState(context);
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ProductCard(
                        product: product,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailScreen(product: product),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: const InputDecoration(
            hintText: 'Search products...',
            hintStyle: TextStyle(color: Color(0xFF94A3B8)),
            prefixIcon: Icon(Icons.search, color: Color(0xFF6366F1)),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildSortButton() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.sort_rounded),
      onSelected: (value) {
        setState(() {
          if (value == 'expiry') {
            if (_sortByExpiry) _sortAscending = !_sortAscending;
            else {
              _sortByExpiry = true;
              _sortAscending = true;
            }
          } else if (value == 'name') {
            if (!_sortByExpiry) _sortAscending = !_sortAscending;
            else {
              _sortByExpiry = false;
              _sortAscending = true;
            }
          }
        });
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'expiry',
          child: Row(
            children: [
              Icon(
                _sortByExpiry ? (_sortAscending ? Icons.arrow_upward : Icons.arrow_downward) : Icons.calendar_today,
                size: 18,
                color: _sortByExpiry ? const Color(0xFF6366F1) : Colors.grey,
              ),
              const SizedBox(width: 12),
              const Text('Sort by Expiry'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'name',
          child: Row(
            children: [
              Icon(
                !_sortByExpiry ? (_sortAscending ? Icons.arrow_upward : Icons.arrow_downward) : Icons.sort_by_alpha,
                size: 18,
                color: !_sortByExpiry ? const Color(0xFF6366F1) : Colors.grey,
              ),
              const SizedBox(width: 12),
              const Text('Sort by Name'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_outlined, size: 80, color: const Color(0xFFE2E8F0)),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty ? 'No products in pantry' : 'No results found',
            style: const TextStyle(fontSize: 18, color: Color(0xFF94A3B8), fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty ? 'Try scanning a product' : 'Try a different keyword',
            style: const TextStyle(color: Color(0xFFCBD5E1)),
          ),
        ],
      ),
    );
  }
}
