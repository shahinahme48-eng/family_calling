import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class UserProfile {
  final String userId;
  final String phoneNumber;
  final String? displayName;
  final String? photoUrl;
  final String status; // 'available', 'away', 'busy', 'offline'
  final DateTime lastSeen;
  final DateTime createdAt;

  UserProfile({
    required this.userId,
    required this.phoneNumber,
    this.displayName,
    this.photoUrl,
    this.status = 'available',
    required this.lastSeen,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'phoneNumber': phoneNumber,
      'displayName': displayName ?? '',
      'photoUrl': photoUrl ?? '',
      'status': status,
      'lastSeen': Timestamp.fromDate(lastSeen),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map, String userId) {
    return UserProfile(
      userId: userId,
      phoneNumber: map['phoneNumber'] ?? '',
      displayName: map['displayName'],
      photoUrl: map['photoUrl'],
      status: map['status'] ?? 'offline',
      lastSeen: (map['lastSeen'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile.fromMap(data, doc.id);
  }
}

class UserManagementService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Create a new user profile in Firestore
  static Future<void> createUserProfile(UserProfile profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(profile.userId)
          .set(profile.toMap(), SetOptions(merge: true));
      developer.log(
        'User profile created: ${profile.userId}',
        name: 'UserManagementService',
      );
    } catch (e) {
      developer.log(
        'Error creating user profile: $e',
        name: 'UserManagementService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get a user profile by ID
  static Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserProfile.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      developer.log(
        'Error getting user profile: $e',
        name: 'UserManagementService',
        error: e,
      );
      return null;
    }
  }

  /// Get current user profile
  static Future<UserProfile?> getCurrentUserProfile() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return null;
    return getUserProfile(currentUser.uid);
  }

  /// Update user status (available, away, busy, offline)
  static Future<void> updateUserStatus(String userId, String status) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'status': status,
        'lastSeen': Timestamp.now(),
      });
      developer.log(
        'User status updated: $userId -> $status',
        name: 'UserManagementService',
      );
    } catch (e) {
      developer.log(
        'Error updating user status: $e',
        name: 'UserManagementService',
        error: e,
      );
      rethrow;
    }
  }

  /// Update user display name
  static Future<void> updateUserProfile(
    String userId,
    String? displayName,
  ) async {
    try {
      final updateData = <String, dynamic>{'lastModified': Timestamp.now()};
      if (displayName != null && displayName.isNotEmpty) {
        updateData['displayName'] = displayName;
      }

      await _firestore.collection('users').doc(userId).update(updateData);
      developer.log(
        'User profile updated: $userId',
        name: 'UserManagementService',
      );
    } catch (e) {
      developer.log(
        'Error updating user profile: $e',
        name: 'UserManagementService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get real-time user profile stream
  static Stream<UserProfile?> getUserProfileStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) {
          if (snapshot.exists) {
            return UserProfile.fromFirestore(snapshot);
          }
          return null;
        })
        .handleError((e) {
          developer.log(
            'Error in getUserProfileStream: $e',
            name: 'UserManagementService',
            error: e,
          );
        });
  }

  /// Upload profile photo to Firebase Storage
  static Future<String> uploadProfilePhoto(
    String userId,
    String filePath,
  ) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File does not exist: $filePath');
      }

      final ref = _storage.ref('profile_photos/$userId');
      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      await _firestore.collection('users').doc(userId).update({
        'photoUrl': downloadUrl,
        'lastModified': Timestamp.now(),
      });

      developer.log(
        'Profile photo uploaded: $userId',
        name: 'UserManagementService',
      );
      return downloadUrl;
    } catch (e) {
      developer.log(
        'Error uploading profile photo: $e',
        name: 'UserManagementService',
        error: e,
      );
      rethrow;
    }
  }

  /// Search for users by phone number
  static Future<List<UserProfile>> searchUsersByPhone(
    String phoneNumber,
  ) async {
    try {
      final query = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .limit(5)
          .get();

      return query.docs.map((doc) => UserProfile.fromFirestore(doc)).toList();
    } catch (e) {
      developer.log(
        'Error searching users by phone: $e',
        name: 'UserManagementService',
        error: e,
      );
      return [];
    }
  }

  /// Delete user profile
  static Future<void> deleteUserProfile(String userId) async {
    try {
      // Delete profile photo if exists
      try {
        await _storage.ref('profile_photos/$userId').delete();
      } catch (e) {
        developer.log(
          'No profile photo to delete',
          name: 'UserManagementService',
        );
      }

      // Delete user document
      await _firestore.collection('users').doc(userId).delete();
      developer.log(
        'User profile deleted: $userId',
        name: 'UserManagementService',
      );
    } catch (e) {
      developer.log(
        'Error deleting user profile: $e',
        name: 'UserManagementService',
        error: e,
      );
      rethrow;
    }
  }
}
