import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Group {
  final String id;
  final String name;
  final String? description;
  final String? photoUrl;
  final String createdBy;
  final List<String> memberIds;
  final DateTime createdAt;
  final DateTime? lastMessage;

  Group({
    required this.id,
    required this.name,
    this.description,
    this.photoUrl,
    required this.createdBy,
    required this.memberIds,
    required this.createdAt,
    this.lastMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description ?? '',
      'photoUrl': photoUrl ?? '',
      'createdBy': createdBy,
      'memberIds': memberIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastMessage': lastMessage != null
          ? Timestamp.fromDate(lastMessage!)
          : null,
    };
  }

  factory Group.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Group(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'],
      photoUrl: data['photoUrl'],
      createdBy: data['createdBy'] ?? '',
      memberIds: List<String>.from(data['memberIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastMessage: (data['lastMessage'] as Timestamp?)?.toDate(),
    );
  }
}

class GroupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Create a new group
  Future<String> createGroup({
    required String groupName,
    required List<String> memberIds,
    String? description,
    String? photoUrl,
  }) async {
    try {
      if (groupName.trim().isEmpty) {
        throw Exception('Group name cannot be empty');
      }

      if (memberIds.isEmpty) {
        throw Exception('Group must have at least one member');
      }

      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Add current user if not already in the list
      final uniqueMembers = {...memberIds, currentUser.uid}.toList();

      final group = Group(
        id: '',
        name: groupName.trim(),
        description: description,
        photoUrl: photoUrl,
        createdBy: currentUser.uid,
        memberIds: uniqueMembers,
        createdAt: DateTime.now(),
      );

      final docRef = await _firestore.collection('groups').add(group.toMap());

      developer.log(
        'Group created: ${group.name} (ID: ${docRef.id})',
        name: 'GroupService',
      );

      return docRef.id;
    } catch (e) {
      developer.log('Error creating group: $e', name: 'GroupService', error: e);
      rethrow;
    }
  }

  /// Get a group by ID
  Future<Group?> getGroup(String groupId) async {
    try {
      final doc = await _firestore.collection('groups').doc(groupId).get();
      if (doc.exists) {
        return Group.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      developer.log('Error getting group: $e', name: 'GroupService', error: e);
      return null;
    }
  }

  /// Get all groups for a user
  Future<List<Group>> fetchUserGroups(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('groups')
          .where('memberIds', arrayContains: userId)
          .orderBy('lastMessage', descending: true)
          .get();

      return snapshot.docs.map((doc) => Group.fromFirestore(doc)).toList();
    } catch (e) {
      developer.log(
        'Error fetching user groups: $e',
        name: 'GroupService',
        error: e,
      );
      return [];
    }
  }

  /// Get user groups as stream for real-time updates
  Stream<List<Group>> getUserGroupsStream(String userId) {
    return _firestore
        .collection('groups')
        .where('memberIds', arrayContains: userId)
        .orderBy('lastMessage', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => Group.fromFirestore(doc)).toList();
        })
        .handleError((e) {
          developer.log(
            'Error in getUserGroupsStream: $e',
            name: 'GroupService',
            error: e,
          );
        });
  }

  /// Add a member to group
  Future<void> addMemberToGroup(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'memberIds': FieldValue.arrayUnion([userId]),
      });

      developer.log(
        'Member added to group: $groupId - $userId',
        name: 'GroupService',
      );
    } catch (e) {
      developer.log(
        'Error adding member to group: $e',
        name: 'GroupService',
        error: e,
      );
      rethrow;
    }
  }

  /// Remove a member from group
  Future<void> removeMemberFromGroup(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'memberIds': FieldValue.arrayRemove([userId]),
      });

      developer.log(
        'Member removed from group: $groupId - $userId',
        name: 'GroupService',
      );
    } catch (e) {
      developer.log(
        'Error removing member from group: $e',
        name: 'GroupService',
        error: e,
      );
      rethrow;
    }
  }

  /// Update group information
  Future<void> updateGroup(
    String groupId, {
    String? name,
    String? description,
    String? photoUrl,
  }) async {
    try {
      final updateData = <String, dynamic>{};

      if (name != null && name.isNotEmpty) {
        updateData['name'] = name.trim();
      }
      if (description != null) {
        updateData['description'] = description;
      }
      if (photoUrl != null) {
        updateData['photoUrl'] = photoUrl;
      }

      if (updateData.isEmpty) {
        throw Exception('No fields to update');
      }

      await _firestore.collection('groups').doc(groupId).update(updateData);

      developer.log('Group updated: $groupId', name: 'GroupService');
    } catch (e) {
      developer.log('Error updating group: $e', name: 'GroupService', error: e);
      rethrow;
    }
  }

  /// Update last message timestamp
  Future<void> updateGroupLastMessage(String groupId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'lastMessage': Timestamp.now(),
      });
    } catch (e) {
      developer.log(
        'Error updating group last message: $e',
        name: 'GroupService',
        error: e,
      );
    }
  }

  /// Delete a group (only creator can delete)
  Future<void> deleteGroup(String groupId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final group = await getGroup(groupId);
      if (group == null) {
        throw Exception('Group not found');
      }

      if (group.createdBy != currentUser.uid) {
        throw Exception('Only group creator can delete the group');
      }

      // Delete all messages in this group
      final messages = await _firestore
          .collection('messages')
          .where('groupId', isEqualTo: groupId)
          .get();

      for (var doc in messages.docs) {
        await doc.reference.delete();
      }

      // Delete the group
      await _firestore.collection('groups').doc(groupId).delete();

      developer.log('Group deleted: $groupId', name: 'GroupService');
    } catch (e) {
      developer.log('Error deleting group: $e', name: 'GroupService', error: e);
      rethrow;
    }
  }

  /// Leave a group
  Future<void> leaveGroup(String groupId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await removeMemberFromGroup(groupId, currentUser.uid);

      developer.log('Left group: $groupId', name: 'GroupService');
    } catch (e) {
      developer.log('Error leaving group: $e', name: 'GroupService', error: e);
      rethrow;
    }
  }

  /// Get group member count
  Future<int> getGroupMemberCount(String groupId) async {
    try {
      final group = await getGroup(groupId);
      return group?.memberIds.length ?? 0;
    } catch (e) {
      developer.log(
        'Error getting group member count: $e',
        name: 'GroupService',
        error: e,
      );
      return 0;
    }
  }

  /// Check if user is member of group
  Future<bool> isUserMemberOfGroup(String groupId, String userId) async {
    try {
      final group = await getGroup(groupId);
      return group?.memberIds.contains(userId) ?? false;
    } catch (e) {
      developer.log(
        'Error checking group membership: $e',
        name: 'GroupService',
        error: e,
      );
      return false;
    }
  }
}
