import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expscanner/data/repositories/product_repository.dart';
import 'package:expscanner/ui/widgets/product_card.dart';
import 'package:expscanner/data/repositories/auth_repository.dart';
import 'package:expscanner/ui/screens/category_detail_screen.dart';
import 'package:expscanner/ui/screens/food_dashboard_screen.dart';
import 'dart:io';
import 'package:expscanner/data/repositories/theme_repository.dart';
import 'package:expscanner/ui/screens/profile_screen.dart';
import 'package:expscanner/ui/screens/barcode_scanner_screen.dart';
import 'package:expscanner/ui/screens/settings_screen.dart';
import 'package:expscanner/ui/screens/ai_assistant_screen.dart';
import 'package:expscanner/ui/screens/product_form_screen.dart';
import 'package:expscanner/ui/screens/history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductRepository>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Theme.of(context).colorScheme.secondary.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: _buildBody(context),
              ),
            ],
          ),
        ),
      ),
      // Floating Action Buttons
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Manual Entry Button (Square + Icon)
          FloatingActionButton(
            heroTag: 'manual_entry',
            onPressed: () {
              // Show category selection dialog
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Add Product Manually'),
                  content: const Text('Select product category:'),
                  actions: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProductFormScreen(category: 'grocery'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_basket, color: Color(0xFF10B981)),
                      label: const Text('Grocery', style: TextStyle(color: Color(0xFF10B981))),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProductFormScreen(category: 'household'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.clean_hands, color: Color(0xFF6366F1)),
                      label: const Text('Household', style: TextStyle(color: Color(0xFF6366F1))),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProductFormScreen(category: 'medicine'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.medication, color: Color(0xFFEC4899)),
                      label: const Text('Medicine', style: TextStyle(color: Color(0xFFEC4899))),
                    ),
                  ],
                ),
              );
            },
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add, color: Color(0xFF6366F1), size: 32),
          ),
          const SizedBox(height: 16),
          // AI Chef Button
          FloatingActionButton.extended(
            heroTag: 'ai_chef',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIAssistantScreen())),
            backgroundColor: const Color(0xFF10B981),
            icon: const Icon(Icons.psychology, color: Colors.white),
            label: const Text('AI Chef', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Consumer<AuthRepository>(
      builder: (context, auth, _) {
        final user = auth.userProfile;
        return Padding(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${user?.name.split(' ').first ?? 'User'}!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Your kitchen assistant',
                    style: TextStyle(color: Color(0xFF475569), fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
               Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                    icon: Icon(Icons.settings, color: Theme.of(context).colorScheme.primary),
                  ),
                  IconButton(
                    onPressed: () => context.read<ThemeRepository>().toggleTheme(),
                    icon: Icon(
                      context.watch<ThemeRepository>().isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ProfileScreen()),
                      );
                    },
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: user?.profilePicturePath != null
                            ? (user!.profilePicturePath!.startsWith('http')
                                ? Image.network(user.profilePicturePath!, fit: BoxFit.cover)
                                : Image.file(File(user.profilePicturePath!), fit: BoxFit.cover))
                            : Container(
                                color: const Color(0xFF6366F1).withOpacity(0.1),
                                child: const Icon(Icons.person, color: Color(0xFF6366F1)),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           const SizedBox(height: 16),
          const Text(
            'Product Categories',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildCategoryCard(
            context,
            title: 'Grocery',
            subtitle: 'Food, Fruits & Vegetables',
            icon: Icons.shopping_basket_rounded,
            color: const Color(0xFF10B981),
            category: 'grocery',
          ),
          const SizedBox(height: 16),
          _buildCategoryCard(
            context,
            title: 'Household & Cosmetics',
            subtitle: 'Cleaning, Hygiene & Beauty',
            icon: Icons.clean_hands_rounded,
            color: const Color(0xFF6366F1),
            category: 'household',
          ),
          const SizedBox(height: 16),
          _buildCategoryCard(
            context,
            title: 'Medicines',
            subtitle: 'Healthcare & Supplements',
            icon: Icons.medication_rounded,
            color: const Color(0xFFEC4899),
            category: 'medicine',
          ),
          const SizedBox(height: 16),
          _buildCategoryCard(
            context,
            title: 'Food Dashboard',
            subtitle: 'Donate surplus food to NGOs',
            icon: Icons.favorite,
            color: const Color(0xFF10B981),
            category: 'food_dashboard',
          ),
          const SizedBox(height: 16),
          _buildCategoryCard(
            context,
            title: 'History & Reports',
            subtitle: 'View Consumed & Expired items',
            icon: Icons.history_edu_rounded,
            color: const Color(0xFF3B82F6),
            category: 'history',
          ),
          const SizedBox(height: 32),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Expiring Soon',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              Consumer<ProductRepository>(
                builder: (context, repo, _) => CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.orange.withOpacity(0.1),
                  child: Text(
                    repo.expiringSoonProducts.length.toString(),
                    style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Consumer<ProductRepository>(
            builder: (context, repo, _) {
              final soon = repo.expiringSoonProducts;
              if (soon.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Center(
                    child: Text('No items expiring soon', style: TextStyle(color: Colors.grey)),
                  ),
                );
              }
              return Column(
                children: soon.take(5).map((product) => ProductCard(product: product)).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Already Expired',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              Consumer<ProductRepository>(
                builder: (context, repo, _) => CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.red.withOpacity(0.1),
                  child: Text(
                    repo.expiredProducts.length.toString(),
                    style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Consumer<ProductRepository>(
            builder: (context, repo, _) {
              final expired = repo.expiredProducts;
              if (expired.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Center(
                    child: Text('No expired items', style: TextStyle(color: Colors.grey)),
                  ),
                );
              }
              return Column(
                children: expired.take(5).map((product) => ProductCard(product: product)).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          
          // Team Credits
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                'Small project by team CODESKY',
                style: TextStyle(
                  color: Colors.lightBlueAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildScannerCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BarcodeScannerScreen(category: 'grocery'),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 20),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Barcode Scanner',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Auto-fill product name & image',
                        style: TextStyle(fontSize: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String category,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (category == 'food_dashboard') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FoodDashboardScreen()),
              );
            } else if (category == 'history') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CategoryDetailScreen(
                    title: title,
                    category: category,
                    icon: icon,
                    color: color,
                  ),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
