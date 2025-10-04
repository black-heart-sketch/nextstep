import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/cupertino.dart';
import 'package:logger/logger.dart';
import 'package:nextstep/api/user_db/user_class.dart';
import 'package:nextstep/api/user_db/user_service.dart';
import 'package:nextstep/utils/shareprferences.dart';
import 'package:nextstep/utils/token.dart';

class UserController extends ChangeNotifier {
  final UserServices _userServices = UserServices();
  final TokenDecode token = TokenDecode();
  final Logger _logger = Logger();
  final CustomSharePreference _prefs = CustomSharePreference();

  User? currentUser;
  List<User>? users;
  bool isLoading = false;
  String? errorMessage;

  UserController() {
    initializeCurrentUser();
    _listenToAuthChanges();
  }

  /// Listen to Firebase Auth state changes
  void _listenToAuthChanges() {
    _userServices.authStateChanges.listen((firebase_auth.User? firebaseUser) async {
      if (firebaseUser != null) {
        await _loadCurrentUserFromFirestore(firebaseUser.uid);
      } else {
        await _clearCurrentUser();
      }
    });
  }

  /// Initialize current user on app start
  Future<void> initializeCurrentUser() async {
    _setLoading(true);
    try {
      // Try to load from shared preferences first
      await getUser();
      
      // If no user in preferences, check Firebase Auth
      // if (currentUser == null && _userServices.currentUser != null) {
        // await _loadCurrentUserFromFirestore(_userServices.currentUser!.uid);
      // }
      
      // Load all users if current user exists
      if (currentUser != null) {
        await getAllUsers();
      }
      
      _logger.i("Current user initialized: ${currentUser?.name}");
    } catch (e) {
      _logger.e("Error initializing current user: $e");
      errorMessage = "Failed to initialize user";
    } finally {
      _setLoading(false);
    }
  }

  /// Create a new user account
  Future<bool> createUser({
    required String password,
    required String name,
    required String email,
    required String username,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final userCredential = await _userServices.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        username: username,
      );
      
      if (userCredential.user != null) {
        await _loadCurrentUserFromFirestore(userCredential.user!.uid);
        _logger.i("User created successfully: ${userCredential.user!.email}");
        return true;
      }
      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _logger.e("Error creating user: $e");
      errorMessage = "Failed to create user account";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in user with email and password
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();
    
    try {
      final userCredential = await _userServices.signInWithEmail(
        email: email,
        password: password,
      );
      
      if (userCredential.user != null) {
        await _loadCurrentUserFromFirestore(userCredential.user!.uid);
        _logger.i("User logged in successfully: ${userCredential.user!.email}");
        return true;
      }
      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _logger.e("Error signing in: $e");
      errorMessage = "Failed to sign in";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in with Google
  // Future<bool> loginWithGoogle() async {
  //   _setLoading(true);
  //   _clearError();
    
  //   try {
  //     final userCredential = await _userServices.signInWithGoogle();
      
  //     if (userCredential.user != null) {
  //       await _loadCurrentUserFromFirestore(userCredential.user!.uid);
  //       _logger.i("User logged in with Google: ${userCredential.user!.email}");
  //       return true;
  //     }
  //     return false;
  //   } on firebase_auth.FirebaseAuthException catch (e) {
  //     _handleAuthError(e);
  //     return false;
  //   } catch (e) {
  //     _logger.e("Error signing in with Google: $e");
  //     errorMessage = "Failed to sign in with Google";
  //     return false;
  //   } finally {
  //     _setLoading(false);
  //   }
  // }

  /// Update user profile
  Future<bool> updateUser({
    required String userId,
    String? displayName,
    String? photoURL,
    String? phoneNumber,
    String? bio,
    DateTime? dateOfBirth,
    String? gender,
    String? address,
    String? role,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _userServices.updateUserProfile(
        uid: userId,
        displayName: displayName,
        photoURL: photoURL,
        phoneNumber: phoneNumber,
        bio: bio,
        dateOfBirth: dateOfBirth,
        gender: gender,
        address: address,
        role: role,
      );
      
      // Reload current user data
      await _loadCurrentUserFromFirestore(userId);
      _logger.i("User updated successfully");
      return true;
    } catch (e) {
      _logger.e("Error updating user: $e");
      errorMessage = "Failed to update user";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update user password
  Future<bool> updatePassword(String newPassword) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _userServices.updatePassword(newPassword);
      _logger.i("Password updated successfully");
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _logger.e("Error updating password: $e");
      errorMessage = "Failed to update password";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update user email
  Future<bool> updateEmail(String newEmail) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _userServices.updateEmail(newEmail);
      _logger.i("Email update initiated");
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _logger.e("Error updating email: $e");
      errorMessage = "Failed to update email";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out user
  Future<bool> signOut() async {
    _setLoading(true);
    _clearError();
    
    try {
      await _userServices.signOut();
      await _clearCurrentUser();
      _logger.i("User signed out successfully");
      return true;
    } catch (e) {
      _logger.e("Error signing out: $e");
      errorMessage = "Failed to sign out";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete user account
  Future<bool> deleteAccount() async {
    _setLoading(true);
    _clearError();
    
    try {
      await _userServices.deleteAccount();
      await _clearCurrentUser();
      _logger.i("Account deleted successfully");
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _logger.e("Error deleting account: $e");
      errorMessage = "Failed to delete account";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _userServices.sendPasswordResetEmail(email);
      _logger.i("Password reset email sent");
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _logger.e("Error sending password reset: $e");
      errorMessage = "Failed to send password reset email";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get current user from Firestore
  Future<void> getUser() async {
    if (currentUser != null) return;

    try {
      // Check if there's a current Firebase Auth user
      final firebaseUser = _userServices.currentUser;
      _logger.d('Current Firebase user: ${firebaseUser?.uid}');

      if (firebaseUser != null) {
        // Load user data from Firestore
        await _loadCurrentUserFromFirestore(firebaseUser.uid);
        _logger.i('Successfully loaded user from Firestore: ${currentUser?.name}');
      } else {
        // No authenticated user, clear current user data
        await _clearCurrentUser();
        _logger.w('No authenticated Firebase user found');
      }
    } catch (e) {
      _logger.e("Error loading current user from Firestore: $e");
      errorMessage = "Failed to load user data";
    }
  }

  /// Get all users (admin function)
  Future<void> getAllUsers() async {
    try {
      // Since your UserServices doesn't have getAllUsers returning List<User>,
      // we'll use the Stream approach
      _userServices.getAllUsers().listen((QuerySnapshot snapshot) {
        users = snapshot.docs.map((doc) {
          return User.fromJson(doc.data() as Map<String, dynamic>);
        }).toList();
        _logger.d("Loaded ${users?.length} users");
        notifyListeners();
      });
    } catch (e) {
      _logger.e("Error getting all users: $e");
      errorMessage = "Failed to load users";
      notifyListeners();
    }
  }

  /// Private method to load current user from Firestore
  Future<void> _loadCurrentUserFromFirestore(String uid) async {
    try {
      final doc = await _userServices.getUserData(uid);
      if (doc.exists) {
        final userData = doc.data()!;
        currentUser = User.fromJson(userData);
        
        // Save to shared preferences
        await _prefs.saveSharepreference('user', json.encode(userData));
        
        notifyListeners();
      }
    } catch (e) {
      _logger.e("Error loading user from Firestore: $e");
    }
  }

  /// Private method to clear current user
  Future<void> _clearCurrentUser() async {
    currentUser = null;
    users = null;
    await _prefs.deletePreference('user');
    notifyListeners();
  }

  /// Private method to set loading state
  void _setLoading(bool loading) {
    isLoading = loading;
    //notifyListeners();
  }

  /// Private method to clear error
  void _clearError() {
    errorMessage = null;
  }

  /// Private method to handle Firebase Auth errors
  void _handleAuthError(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        errorMessage = 'No user found with this email';
        break;
      case 'wrong-password':
        errorMessage = 'Wrong password provided';
        break;
      case 'email-already-in-use':
        errorMessage = 'An account already exists with this email';
        break;
      case 'weak-password':
        errorMessage = 'The password provided is too weak';
        break;
      case 'invalid-email':
        errorMessage = 'The email address is not valid';
        break;
      case 'requires-recent-login':
        errorMessage = 'Please log in again to perform this action';
        break;
      default:
        errorMessage = e.message ?? 'An authentication error occurred';
    }
    _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
  }

  /// Check if username is available
  Future<bool> isUsernameAvailable(String username) async {
    try {
      return await _userServices.isUsernameAvailable(username);
    } catch (e) {
      _logger.e("Error checking username availability: $e");
      return false;
    }
  }

  /// Update username
  Future<bool> updateUsername(String newUsername) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _userServices.updateUsername(newUsername);
      
      // Reload current user data
      if (_userServices.currentUser != null) {
        await _loadCurrentUserFromFirestore(_userServices.currentUser!.uid);
      }
      
      _logger.i("Username updated successfully");
      return true;
    } catch (e) {
      _logger.e("Error updating username: $e");
      errorMessage = "Failed to update username";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Check if user is logged in
  bool get isLoggedIn => currentUser != null && _userServices.currentUser != null;

  /// Get current user ID
  String? get currentUserId => _userServices.currentUser?.uid;

  @override
  void dispose() {
    super.dispose();
  }
}