import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Message {
  final String id;
  final String senderUid;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final String? recipientUid; // For one-to-one messages
  final String? groupId; // For group messages
  final bool isEdited;

  Message({
    required this.id,
    required this.senderUid,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.recipientUid,
    this.groupId,
    this.isEdited = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'senderUid': senderUid,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'recipientUid': recipientUid,
      'groupId': groupId,
      'isEdited': isEdited,
    };
  }

  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Message(
      id: doc.id,
      senderUid: data['senderUid'] ?? '',
      senderName: data['senderName'] ?? 'Unknown',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      recipientUid: data['recipientUid'],
      groupId: data['groupId'],
      isEdited: data['isEdited'] ?? false,
    );
  }
}

class MessagingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Send a one-to-one message
  Future<void> sendOneToOneMessage(
    String messageText,
    String recipientUid,
    String senderName,
  ) async {
    try {
      if (messageText.trim().isEmpty) {
        throw Exception('Message cannot be empty');
      }

      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final message = Message(
        id: '', // Will be set by Firestore
        senderUid: currentUser.uid,
        senderName: senderName,
        text: messageText.trim(),
        timestamp: DateTime.now(),
        recipientUid: recipientUid,
      );

      await _firestore.collection('messages').add(message.toMap());

      developer.log(
        'One-to-one message sent to $recipientUid',
        name: 'MessagingService',
      );
    } catch (e) {
      developer.log(
        'Error sending one-to-one message: $e',
        name: 'MessagingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Send a group message
  Future<void> sendGroupMessage(
    String messageText,
    String groupId,
    String senderName,
  ) async {
    try {
      if (messageText.trim().isEmpty) {
        throw Exception('Message cannot be empty');
      }

      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final message = Message(
        id: '',
        senderUid: currentUser.uid,
        senderName: senderName,
        text: messageText.trim(),
        timestamp: DateTime.now(),
        groupId: groupId,
      );

      await _firestore.collection('messages').add(message.toMap());

      developer.log('Group message sent to $groupId', name: 'MessagingService');
    } catch (e) {
      developer.log(
        'Error sending group message: $e',
        name: 'MessagingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get messages stream for a group
  Stream<QuerySnapshot<Map<String, dynamic>>> getGroupMessagesStream(
    String groupId,
  ) {
    return _firestore
        .collection('messages')
        .where('groupId', isEqualTo: groupId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// Get messages stream for one-to-one conversation
  Stream<QuerySnapshot<Map<String, dynamic>>> getOneToOneMessagesStream(
    String otherUserId,
  ) {
    final currentUid = _auth.currentUser?.uid;
    if (currentUid == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('messages')
        .where('recipientUid', isEqualTo: otherUserId)
        .where('senderUid', isEqualTo: currentUid)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .handleError((e) {
          developer.log(
            'Error in getOneToOneMessagesStream: $e',
            name: 'MessagingService',
            error: e,
          );
        });
  }

  /// Get all messages (for backward compatibility with existing UI)
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessagesStream() {
    return _firestore
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .handleError((e) {
          developer.log(
            'Error in getMessagesStream: $e',
            name: 'MessagingService',
            error: e,
          );
        });
  }

  /// Delete a message
  Future<void> deleteMessage(String docId) async {
    try {
      await _firestore.collection('messages').doc(docId).delete();
      developer.log('Message deleted: $docId', name: 'MessagingService');
    } catch (e) {
      developer.log(
        'Error deleting message: $e',
        name: 'MessagingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Edit a message
  Future<void> editMessage(String docId, String newText) async {
    try {
      if (newText.trim().isEmpty) {
        throw Exception('Message cannot be empty');
      }

      await _firestore.collection('messages').doc(docId).update({
        'text': newText.trim(),
        'isEdited': true,
      });

      developer.log('Message edited: $docId', name: 'MessagingService');
    } catch (e) {
      developer.log(
        'Error editing message: $e',
        name: 'MessagingService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get message count for a group
  Future<int> getGroupMessageCount(String groupId) async {
    try {
      final snapshot = await _firestore
          .collection('messages')
          .where('groupId', isEqualTo: groupId)
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      developer.log(
        'Error getting message count: $e',
        name: 'MessagingService',
        error: e,
      );
      return 0;
    }
  }
}
