import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logger/logger.dart';

// Import with alias to avoid naming conflicts
import 'user_class.dart' as user_model;

class UserServices {
  // Firebase services
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  // final GoogleSignIn _googleSignIn = GoogleSignIn();
  final Logger _logger = Logger();
  
  // Collection references
  final CollectionReference<Map<String, dynamic>> _usersCollection = 
      FirebaseFirestore.instance.collection('users');
  
  // Getters
  firebase_auth.User? get currentUser => _auth.currentUser;
  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();
  
  /// Get a stream of all users in the system
  Stream<QuerySnapshot<Map<String, dynamic>>> getUsersStream() {
    return _usersCollection.snapshots();
  }

  /// Signs up a new user with email and password
  Future<firebase_auth.UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String username,
  }) async {
    try {
      // Create user with email and password
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final user = userCredential.user;
      if (user == null) {
        throw Exception('User creation failed');
      }
      
      // Update user display name
      await user.updateDisplayName(name);
      
      // Save additional user data in Firestore
      await _usersCollection.doc(user.uid).set({
        'uid': user.uid,
        'email': email,
        'name': name,
        'username': username,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'role': 'Visitor', // Default role
        'emailVerified': false,
      });
      
      // Send email verification
      await user.sendEmailVerification();
      
      return userCredential;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Error creating user: $e');
      rethrow;
    }
  }

  /// Signs in a user with email and password
  Future<firebase_auth.UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update last login timestamp
      await _usersCollection.doc(userCredential.user?.uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
      
      return userCredential;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Error signing in: $e');
      rethrow;
    }
  }
  
  /// Signs in a user with Google authentication
  // Future<firebase_auth.UserCredential> signInWithGoogle() async {
  //   try {
  //     // Trigger the Google sign-in flow
  //     final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
  //     if (googleUser == null) {
  //       throw Exception('Google sign in was cancelled');
  //     }
      
  //     // Obtain the auth details from the request
  //     final GoogleSignInAuthentication googleAuth = 
  //         await googleUser.authentication;
      
  //     // Create a new credential
  //     final credential = firebase_auth.GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );
      
  //     // Sign in to Firebase with the Google credential
  //     final userCredential = await _auth.signInWithCredential(credential);
  //     final user = userCredential.user;
      
  //     if (user == null) {
  //       throw Exception('Google sign in failed');
  //     }
      
  //     // Check if user is new
  //     if (userCredential.additionalUserInfo?.isNewUser ?? false) {
  //       await _usersCollection.doc(user.uid).set({
  //         'uid': user.uid,
  //         'email': user.email,
  //         'name': user.displayName,
  //         'photoUrl': user.photoURL,
  //         'createdAt': FieldValue.serverTimestamp(),
  //         'updatedAt': FieldValue.serverTimestamp(),
  //         'lastLogin': FieldValue.serverTimestamp(),
  //         'role': 'user',
  //         'emailVerified': user.emailVerified,
  //       });
  //     } else {
  //       // Update last login for existing users
  //       await _usersCollection.doc(user.uid).update({
  //         'lastLogin': FieldValue.serverTimestamp(),
  //         'emailVerified': user.emailVerified,
  //       });
  //     }
      
  //     return userCredential;
  //   } on firebase_auth.FirebaseAuthException catch (e) {
  //     _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
  //     rethrow;
  //   } catch (e) {
  //     _logger.e('Error signing in with Google: $e');
  //     rethrow;
  //   }
  // }

  /// Signs out the current user
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
      //  _googleSignIn.signOut(),
      ]);
    } catch (e) {
      _logger.e('Error signing out: $e');
      rethrow;
    }
  }
  
  /// Gets user data from Firestore by UID
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserData(String uid) async {
    try {
      return await _usersCollection.doc(uid).get();
    } catch (e) {
      _logger.e('Error getting user data: $e');
      rethrow;
    }
  }
  
  /// Streams user data from Firestore
  Stream<DocumentSnapshot<Map<String, dynamic>>> streamUserData(String uid) {
    try {
      return _usersCollection.doc(uid).snapshots();
    } catch (e) {
      _logger.e('Error streaming user data: $e');
      rethrow;
    }
  }
  
  /// Updates user profile information
  Future<void> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoURL,
    String? phoneNumber,
    String? bio,
    DateTime? dateOfBirth,
    String? gender,
    String? address,
    String? role,
    String? password,
    File? profileImage,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No authenticated user');
      
      final Map<String, dynamic> updateData = {
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Update display name if provided
      if (displayName != null) {
        await user.updateDisplayName(displayName);
        updateData['name'] = displayName;
      }

      // Update photo URL if provided
      if (photoURL != null) {
        await user.updatePhotoURL(photoURL);
        updateData['photoUrl'] = photoURL;
      }

      // Update other fields
      if (phoneNumber != null) updateData['phoneNumber'] = phoneNumber;
      if (bio != null) updateData['bio'] = bio;
      if (dateOfBirth != null) updateData['dateOfBirth'] = dateOfBirth;
      if (gender != null) updateData['gender'] = gender;
      if (address != null) updateData['address'] = address;

      // Update Firestore
      await _usersCollection.doc(uid).update(updateData);
      
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Error updating user profile: $e');
      rethrow;
    }
  }

  /// Updates the user's email address
  Future<void> updateEmail(String newEmail) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No authenticated user');
      
      await user.verifyBeforeUpdateEmail(newEmail);
      await _usersCollection.doc(user.uid).update({
        'email': newEmail,
        'emailVerified': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Error updating email: $e');
      rethrow;
    }
  }

  /// Updates the user's password
  Future<void> updatePassword(String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No authenticated user');
      
      await user.updatePassword(newPassword);
      
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Error updating password: $e');
      rethrow;
    }
  }

  /// Sends a password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Error sending password reset email: $e');
      rethrow;
    }
  }

  /// Deletes the current user's account
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No authenticated user');
      
      // Delete user data from Firestore
      await _usersCollection.doc(user.uid).delete();
      
      // Delete user from Firebase Auth
      await user.delete();
      
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Error deleting account: $e');
      rethrow;
    }
  }

  /// Checks if a username is available
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final snapshot = await _usersCollection
          .where('username', isEqualTo: username.toLowerCase())
          .limit(1)
          .get();
      
      return snapshot.docs.isEmpty;
    } catch (e) {
      _logger.e('Error checking username availability: $e');
      rethrow;
    }
  }

  /// Updates the user's username
  Future<void> updateUsername(String newUsername) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No authenticated user');
      
      final isAvailable = await isUsernameAvailable(newUsername);
      if (!isAvailable) {
        throw Exception('Username is already taken');
      }
      
      await _usersCollection.doc(user.uid).update({
        'username': newUsername.toLowerCase(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
    } catch (e) {
      _logger.e('Error updating username: $e');
      rethrow;
    }
  }

  /// Delete user account (admin function)
  Future<void> deleteUser(String uid) async {
    try {
      // Delete user data from Firestore
      await _usersCollection.doc(uid).delete();
      
      // Note: Cannot delete other users from Firebase Auth directly
      // This would require Admin SDK on the backend
      _logger.w('User data deleted from Firestore. Auth deletion requires backend Admin SDK.');
      
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Error deleting user: $e');
      rethrow;
    }
  }

  /// Update user role (admin only)
  Future<void> updateUserRole({
    required String uid,
    required String role,
  }) async {
    try {
      await _usersCollection.doc(uid).update({
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      _logger.e('Error updating user role: $e');
      rethrow;
    }
  }

  /// Get user by ID
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserById(String uid) async {
    try {
      return await _usersCollection.doc(uid).get();
    } catch (e) {
      _logger.e('Error getting user by ID: $e');
      rethrow;
    }
  }

  /// Get all users (admin only)
  Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers() {
    return _usersCollection.orderBy('createdAt', descending: true).snapshots();
  }

  /// Check if email exists
  // Future<bool> checkEmailExists(String email) async {
  //   try {
  //     final methods = await _auth.fetchSignInMethodsForEmail(email);
  //     return methods.isNotEmpty;
  //   } on firebase_auth.FirebaseAuthException catch (e) {
  //     if (e.code == 'user-not-found') {
  //       return false;
  //     }
  //     rethrow;
  //   } catch (e) {
  //     _logger.e('Error checking if email exists: $e');
  //     rethrow;
  //   }
  // }
}