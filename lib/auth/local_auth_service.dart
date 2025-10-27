import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class LocalUser {
  final String uid;
  final String name;
  final String email;
  final String password;
  final DateTime createdAt;

  LocalUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.password,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'email': email,
        'password': password,
        'createdAt': createdAt.toIso8601String(),
      };

  factory LocalUser.fromJson(Map<String, dynamic> json) => LocalUser(
        uid: json['uid'],
        name: json['name'],
        email: json['email'],
        password: json['password'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class LocalAuthService {
  static final LocalAuthService _instance = LocalAuthService._internal();
  factory LocalAuthService() => _instance;
  LocalAuthService._internal();

  LocalUser? _currentUser;
  final _authStateController = ValueNotifier<LocalUser?>(null);

  LocalUser? get currentUser => _currentUser;
  ValueNotifier<LocalUser?> get authStateChanges => _authStateController;

  Future<File> _getUsersFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/local_users.json');
  }

  Future<List<LocalUser>> _loadUsers() async {
    try {
      final file = await _getUsersFile();
      if (!await file.exists()) {
        return [];
      }
      final contents = await file.readAsString();
      final List<dynamic> jsonList = json.decode(contents);
      return jsonList.map((json) => LocalUser.fromJson(json)).toList();
    } catch (e) {
      print('Error loading users: $e');
      return [];
    }
  }

  Future<void> _saveUsers(List<LocalUser> users) async {
    try {
      final file = await _getUsersFile();
      final jsonList = users.map((user) => user.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      print('Error saving users: $e');
      throw Exception('Failed to save user data');
    }
  }

  Future<LocalUser> createAccount({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Validate inputs
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        throw Exception('All fields are required');
      }

      if (password.length < 6) {
        throw Exception('weak-password');
      }

      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
      if (!emailRegex.hasMatch(email)) {
        throw Exception('invalid-email');
      }

      // Load existing users
      final users = await _loadUsers();

      // Check if email already exists
      if (users.any((user) => user.email.toLowerCase() == email.toLowerCase())) {
        throw Exception('email-already-in-use');
      }

      // Create new user
      final newUser = LocalUser(
        uid: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
        password: password, // In production, this should be hashed
        createdAt: DateTime.now(),
      );

      // Add to users list and save
      users.add(newUser);
      await _saveUsers(users);

      return newUser;
    } catch (e) {
      rethrow;
    }
  }

  Future<LocalUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Load existing users
      final users = await _loadUsers();

      // Find user with matching email
      final user = users.firstWhere(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
        orElse: () => throw Exception('user-not-found'),
      );

      // Check password
      if (user.password != password) {
        throw Exception('wrong-password');
      }

      // Set current user
      _currentUser = user;
      _authStateController.value = user;

      return user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    _currentUser = null;
    _authStateController.value = null;
  }

  // Helper method to check if user is signed in
  bool isSignedIn() {
    return _currentUser != null;
  }
}

// Global instance
final localAuthService = LocalAuthService();
