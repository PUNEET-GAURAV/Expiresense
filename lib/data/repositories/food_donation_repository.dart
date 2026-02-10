import 'package:flutter/foundation.dart';
import '../../services/database_helper.dart';
import '../models/food_donation.dart';
import '../models/ngo.dart';

class FoodDonationRepository extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  
  List<FoodDonation> _donations = [];
  List<NGO> _ngos = [];
  bool _isLoading = false;

  List<FoodDonation> get donations => _donations;
  List<NGO> get ngos => _ngos;
  bool get isLoading => _isLoading;

  // Get user's donations
  List<FoodDonation> getUserDonations(String userId) {
    return _donations.where((d) => d.userId == userId).toList();
  }

  // Get available donations
  List<FoodDonation> get availableDonations {
    return _donations.where((d) => d.status == 'available').toList();
  }

  // Get donated items
  List<FoodDonation> get donatedItems {
    return _donations.where((d) => d.status == 'donated').toList();
  }

  // Load all donations
  Future<void> loadDonations() async {
    _isLoading = true;
    notifyListeners();

    try {
      _donations = await _db.getAllFoodDonations();
    } catch (e) {
      debugPrint('Error loading donations: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load NGOs
  Future<void> loadNGOs() async {
    try {
      _ngos = await _db.getAllNGOs();
      // If no NGOs found, try to insert sample NGOs
      if (_ngos.isEmpty) {
        await _db.insertSampleNGOsPublic();
        _ngos = await _db.getAllNGOs();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading NGOs: $e');
    }
  }

  // Force refresh NGOs (for live fetch)
  Future<void> refreshNGOs() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // Simulate fetching from API
      await Future.delayed(const Duration(milliseconds: 500));
      _ngos = await _db.getAllNGOs();
      if (_ngos.isEmpty) {
        await _db.insertSampleNGOsPublic();
        _ngos = await _db.getAllNGOs();
      }
    } catch (e) {
      debugPrint('Error refreshing NGOs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add donation
  Future<void> addDonation(FoodDonation donation) async {
    try {
      final id = await _db.insertFoodDonation(donation);
      await loadDonations();
      debugPrint('Donation added with ID: $id');
    } catch (e) {
      debugPrint('Error adding donation: $e');
      rethrow;
    }
  }

  // Update donation status
  Future<void> updateDonationStatus(String donationId, String status, {String? ngoId, String? ngoName}) async {
    try {
      final donation = _donations.firstWhere((d) => d.id == donationId);
      final updatedDonation = donation.copyWith(
        status: status,
        ngoId: ngoId,
        ngoName: ngoName,
      );
      
      await _db.updateFoodDonation(updatedDonation);
      await loadDonations();
    } catch (e) {
      debugPrint('Error updating donation status: $e');
      rethrow;
    }
  }

  // Delete donation
  Future<void> deleteDonation(String id) async {
    try {
      await _db.deleteFoodDonation(id);
      await loadDonations();
    } catch (e) {
      debugPrint('Error deleting donation: $e');
      rethrow;
    }
  }

  // Get nearby NGOs (simplified - in production you'd use actual location)
  List<NGO> getNearbyNGOs({double? userLat, double? userLon, double radiusKm = 50.0}) {
    if (userLat == null || userLon == null) {
      return _ngos; // Return all if no location
    }

    return _ngos.where((ngo) {
      final distance = ngo.distanceFrom(userLat, userLon);
      return distance <= radiusKm;
    }).toList();
  }

  // Get NGO by ID
  NGO? getNGOById(String id) {
    try {
      return _ngos.firstWhere((ngo) => ngo.id == id);
    } catch (e) {
      return null;
    }
  }
}
