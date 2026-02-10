import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expscanner/data/models/user_profile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:expscanner/services/notification_service.dart';

class AuthRepository extends ChangeNotifier {
  UserProfile? _userProfile;
  bool _isLoading = true;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  
  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _userProfile != null;

  AuthRepository() {
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    _isLoading = true;
    notifyListeners();

    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        _userProfile = UserProfile(
          name: user.displayName ?? "User",
          id: user.email ?? user.uid,
          profilePicturePath: user.photoURL,
          isLoggedIn: true,
        );
      } else {
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString('user_profile');
        if (userJson != null) {
          final Map<String, dynamic> userMap = json.decode(userJson);
          _userProfile = UserProfile.fromMap(userMap);
        }
      }
    } catch (e) {
      debugPrint('Error checking auth state: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserProfile?> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return null; 
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: null,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        final profile = UserProfile(
          name: user.displayName ?? "User",
          id: user.email ?? user.uid,
          profilePicturePath: user.photoURL,
          isLoggedIn: true,
        );
        
        _userProfile = profile;
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_profile', json.encode(profile.toMap()));

        NotificationService.showWelcomeNotification(profile.name);
        
        return profile;
      }
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      String errorMessage = 'Sign-in failed. Please try again.';
      
      if (e.toString().contains('ApiException: 10')) {
        errorMessage = 'Configuration Error: SHA-1 fingerprint mismatch. Please ensuring your debug keystore SHA-1 is added to Firebase Console.';
      } else if (e.toString().contains('network_error')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('sign_in_canceled')) {
        errorMessage = 'Sign-in canceled by user.';
      }
      
      throw errorMessage;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  Future<void> logout() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_profile');
      
      _userProfile = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  // Phone Login (simulated - for demo purposes)
  Future<void> loginWithPhone(String phone) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user_profile');
      
      if (userJson != null) {
        final Map<String, dynamic> userMap = json.decode(userJson);
        _userProfile = UserProfile.fromMap(userMap);
      } else {
        // If no existing profile, create a new one with phone
        _userProfile = UserProfile(
          name: 'User',
          id: '+91$phone',
          profilePicturePath: null,
          isLoggedIn: true,
        );
        await prefs.setString('user_profile', json.encode(_userProfile!.toMap()));
      }
      
      NotificationService.showWelcomeNotification(_userProfile!.name);
    } catch (e) {
      debugPrint('Phone login error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Phone Signup
  Future<void> signUpWithPhone(String name, String phone) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final profile = UserProfile(
        name: name,
        id: '+91$phone',
        profilePicturePath: null,
        isLoggedIn: true,
      );
      
      _userProfile = profile;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_profile', json.encode(profile.toMap()));
      
      NotificationService.showWelcomeNotification(name);
    } catch (e) {
      debugPrint('Phone signup error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
