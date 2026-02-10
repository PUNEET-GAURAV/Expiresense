import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expscanner/data/repositories/food_donation_repository.dart';
import 'package:expscanner/data/repositories/auth_repository.dart';
import 'package:expscanner/data/repositories/product_repository.dart';
import 'package:expscanner/ui/screens/add_food_donation_screen.dart';
import 'package:expscanner/ui/screens/ngo_list_screen.dart';
import 'package:expscanner/data/models/food_donation.dart';
import 'package:expscanner/services/ai_service.dart';
import 'package:intl/intl.dart';

class FoodDashboardScreen extends StatefulWidget {
  const FoodDashboardScreen({super.key});

  @override
  State<FoodDashboardScreen> createState() => _FoodDashboardScreenState();
}

class _FoodDashboardScreenState extends State<FoodDashboardScreen> {
  String? _aiTip;
  bool _isLoadingTip = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodDonationRepository>().loadDonations();
      context.read<FoodDonationRepository>().loadNGOs();
      _loadAITip();
    });
  }

  Future<void> _loadAITip() async {
    setState(() => _isLoadingTip = true);
    
    final products = context.read<ProductRepository>().products;
    final expiringItems = products
        .where((p) => p.daysUntilExpiry <= 3 && p.daysUntilExpiry >= 0)
        .map((p) => p.name)
        .toList();
    
    final tip = await AIService.getFoodWasteTips(expiringItems);
    
    if (mounted) {
      setState(() {
        _aiTip = tip;
        _isLoadingTip = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : null,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                : [const Color(0xFF10B981).withOpacity(0.1), const Color(0xFF6366F1).withOpacity(0.05)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, isDark),
              Expanded(
                child: _buildBody(context, isDark),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddFoodDonationScreen()),
          );
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Donate Food', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.favorite, color: Color(0xFF10B981), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Food Dashboard',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'AI-Powered Food Sharing',
                  style: TextStyle(color: isDark ? Colors.white60 : const Color(0xFF475569), fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NGOListScreen()),
              );
            },
            icon: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEC4899).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.people, color: Color(0xFFEC4899)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Tip Card
          _buildAITipCard(isDark),
          
          const SizedBox(height: 24),
          
          // Stats Section
          _buildStatsSection(isDark),
          
          const SizedBox(height: 24),
          
          // Quick Actions
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _buildActionCard('🍳 Get Recipes', 'Use expiring items', const Color(0xFF6366F1), isDark, _showRecipes)),
              const SizedBox(width: 12),
              Expanded(child: _buildActionCard('🏢 View NGOs', 'Find donation centers', const Color(0xFFEC4899), isDark, () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const NGOListScreen()));
              })),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // My Donations Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Donations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              Consumer<FoodDonationRepository>(
                builder: (context, repo, _) => CircleAvatar(
                  radius: 12,
                  backgroundColor: const Color(0xFF10B981).withOpacity(0.1),
                  child: Text(
                    repo.donations.length.toString(),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF10B981), fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          Consumer<FoodDonationRepository>(
            builder: (context, repo, _) {
              if (repo.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (repo.donations.isEmpty) {
                return _buildEmptyState(isDark);
              }
              
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: repo.donations.length,
                itemBuilder: (context, index) {
                  return _buildDonationCard(repo.donations[index], isDark);
                },
              );
            },
          ),
          
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildAITipCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.psychology, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'AI Food Waste Tips',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white70),
                onPressed: _loadAITip,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoadingTip)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else
            Text(
              _aiTip ?? '♻️ Reduce food waste by planning meals ahead and storing items properly!',
              style: const TextStyle(color: Colors.white, height: 1.5),
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(bool isDark) {
    return Consumer<FoodDonationRepository>(
      builder: (context, repo, _) {
        final donated = repo.donatedItems.length;
        final available = repo.availableDonations.length;
        
        return Row(
          children: [
            Expanded(child: _buildStatCard('$donated', 'Donated', Icons.check_circle, const Color(0xFF10B981), isDark)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('$available', 'Available', Icons.pending, const Color(0xFF6366F1), isDark)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('${repo.ngos.length}', 'NGOs', Icons.people, const Color(0xFFEC4899), isDark)),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          Text(label, style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, String subtitle, Color color, bool isDark, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(Icons.volunteer_activism, size: 64, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'No donations yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 8),
          Text(
            'Start by donating surplus food to help reduce waste',
            textAlign: TextAlign.center,
            style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationCard(FoodDonation donation, bool isDark) {
    final statusColor = donation.status == 'donated' 
        ? const Color(0xFF10B981) 
        : const Color(0xFF6366F1);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              donation.status == 'donated' ? Icons.check_circle : Icons.pending,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  donation.foodName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${donation.quantity} ${donation.unit}',
                  style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              donation.status.toUpperCase(),
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showRecipes() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final products = context.read<ProductRepository>().products;
    final expiringItems = products
        .where((p) => p.daysUntilExpiry <= 5 && p.daysUntilExpiry >= 0)
        .map((p) => p.name)
        .toList();

    final recipes = await AIService.getRecipeSuggestions(expiringItems);

    if (mounted) {
      Navigator.pop(context);
      
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark 
                ? const Color(0xFF1E293B) 
                : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Icon(Icons.restaurant, color: Color(0xFF6366F1)),
                  SizedBox(width: 12),
                  Text('AI Recipe Suggestions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(recipes, style: const TextStyle(height: 1.6)),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}
