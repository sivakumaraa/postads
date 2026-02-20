import 'package:flutter/material.dart';
import 'package:postads_app/models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  bool _isAuthenticated = false;

  // Getters
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;

  // Mock social login methods
  Future<User?> signInWithGoogle() async {
    // Simulate Google sign-in
    await Future.delayed(const Duration(seconds: 1));
    
    _currentUser = User(
      id: 1,
      username: 'john_doe',
      email: 'john.doe@gmail.com',
      avatarUrl: 'https://picsum.photos/seed/john/100/100.jpg',
      socialProvider: 'google',
      socialId: 'google_12345',
      createdAt: DateTime.now(),
    );
    
    _isAuthenticated = true;
    return _currentUser;
  }

  Future<User?> signInWithFacebook() async {
    // Simulate Facebook sign-in
    await Future.delayed(const Duration(seconds: 1));
    
    _currentUser = User(
      id: 2,
      username: 'jane_smith',
      email: 'jane.smith@facebook.com',
      avatarUrl: 'https://picsum.photos/seed/jane/100/100.jpg',
      socialProvider: 'facebook',
      socialId: 'facebook_67890',
      createdAt: DateTime.now(),
    );
    
    _isAuthenticated = true;
    return _currentUser;
  }

  Future<User?> signInWithApple() async {
    // Simulate Apple sign-in
    await Future.delayed(const Duration(seconds: 1));
    
    _currentUser = User(
      id: 3,
      username: 'apple_user',
      email: 'user@icloud.com',
      avatarUrl: 'https://picsum.photos/seed/apple/100/100.jpg',
      socialProvider: 'apple',
      socialId: 'apple_11111',
      createdAt: DateTime.now(),
    );
    
    _isAuthenticated = true;
    return _currentUser;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
    _isAuthenticated = false;
  }

  // Check if user is logged in
  Future<bool> checkAuthStatus() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _isAuthenticated;
  }

  // Get user profile image
  String getUserAvatar() {
    return _currentUser?.avatarUrl ?? 'https://picsum.photos/seed/default/100/100.jpg';
  }

  // Get user display name
  String getUserDisplayName() {
    return _currentUser?.username ?? 'Guest User';
  }

  // Get user email
  String getUserEmail() {
    return _currentUser?.email ?? '';
  }
}
