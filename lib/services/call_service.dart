import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CallLog {
  final String id;
  final String callerId;
  final String callerName;
  final String? receiverId;
  final String? receiverName;
  final String? groupId;
  final String callType; // 'voice' or 'video'
  final DateTime timestamp;
  final String status; // 'dialed', 'received', 'missed', 'declined', 'ended'
  final int? durationSeconds;

  CallLog({
    required this.id,
    required this.callerId,
    required this.callerName,
    this.receiverId,
    this.receiverName,
    this.groupId,
    required this.callType,
    required this.timestamp,
    required this.status,
    this.durationSeconds,
  });

  Map<String, dynamic> toMap() {
    return {
      'callerId': callerId,
      'callerName': callerName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'groupId': groupId,
      'callType': callType,
      'timestamp': Timestamp.fromDate(timestamp),
      'status': status,
      'durationSeconds': durationSeconds,
    };
  }

  factory CallLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CallLog(
      id: doc.id,
      callerId: data['callerId'] ?? '',
      callerName: data['callerName'] ?? 'Unknown',
      receiverId: data['receiverId'],
      receiverName: data['receiverName'],
      groupId: data['groupId'],
      callType: data['callType'] ?? 'voice',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'dialed',
      durationSeconds: data['durationSeconds'],
    );
  }
}

class CallService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Log a one-to-one call (voice or video)
  Future<String> logOneToOneCall({
    required String receiverId,
    required String receiverName,
    required String callType, // 'voice' or 'video'
    required String callerName,
  }) async {
    try {
      if (callType != 'voice' && callType != 'video') {
        throw Exception('Invalid callType. Must be "voice" or "video"');
      }

      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final callLog = CallLog(
        id: '',
        callerId: currentUser.uid,
        callerName: callerName,
        receiverId: receiverId,
        receiverName: receiverName,
        callType: callType,
        timestamp: DateTime.now(),
        status: 'dialed',
      );

      final docRef = await _firestore
          .collection('callLogs')
          .add(callLog.toMap());

      developer.log(
        'One-to-one call logged: $callType call to $receiverId',
        name: 'CallService',
      );

      return docRef.id;
    } catch (e) {
      developer.log(
        'Error logging one-to-one call: $e',
        name: 'CallService',
        error: e,
      );
      rethrow;
    }
  }

  /// Log a group call
  Future<String> logGroupCall({
    required String groupId,
    required String callType, // 'voice' or 'video'
    required String callerName,
  }) async {
    try {
      if (callType != 'voice' && callType != 'video') {
        throw Exception('Invalid callType. Must be "voice" or "video"');
      }

      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final callLog = CallLog(
        id: '',
        callerId: currentUser.uid,
        callerName: callerName,
        groupId: groupId,
        callType: callType,
        timestamp: DateTime.now(),
        status: 'dialed',
      );

      final docRef = await _firestore
          .collection('callLogs')
          .add(callLog.toMap());

      developer.log(
        'Group call logged: $callType call to group $groupId',
        name: 'CallService',
      );

      return docRef.id;
    } catch (e) {
      developer.log(
        'Error logging group call: $e',
        name: 'CallService',
        error: e,
      );
      rethrow;
    }
  }

  /// Update call status
  Future<void> updateCallStatus(String callLogId, String newStatus) async {
    try {
      if (![
        'dialed',
        'received',
        'missed',
        'declined',
        'ended',
      ].contains(newStatus)) {
        throw Exception(
          'Invalid status. Must be one of: dialed, received, missed, declined, ended',
        );
      }

      await _firestore.collection('callLogs').doc(callLogId).update({
        'status': newStatus,
      });

      developer.log(
        'Call status updated: $callLogId -> $newStatus',
        name: 'CallService',
      );
    } catch (e) {
      developer.log(
        'Error updating call status: $e',
        name: 'CallService',
        error: e,
      );
      rethrow;
    }
  }

  /// Update call duration
  Future<void> updateCallDuration(String callLogId, int durationSeconds) async {
    try {
      await _firestore.collection('callLogs').doc(callLogId).update({
        'durationSeconds': durationSeconds,
        'status': 'ended',
      });

      developer.log(
        'Call duration updated: $callLogId - ${durationSeconds}s',
        name: 'CallService',
      );
    } catch (e) {
      developer.log(
        'Error updating call duration: $e',
        name: 'CallService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get call history for current user
  Future<List<CallLog>> getCallLogs(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('callLogs')
          .where('callerId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) => CallLog.fromFirestore(doc)).toList();
    } catch (e) {
      developer.log(
        'Error getting call logs: $e',
        name: 'CallService',
        error: e,
      );
      return [];
    }
  }

  /// Get call history as stream for real-time updates
  Stream<List<CallLog>> getCallLogsStream(String userId) {
    return _firestore
        .collection('callLogs')
        .where('callerId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => CallLog.fromFirestore(doc))
              .toList();
        })
        .handleError((e) {
          developer.log(
            'Error in getCallLogsStream: $e',
            name: 'CallService',
            error: e,
          );
        });
  }

  /// Get call history with a specific contact
  Future<List<CallLog>> getCallHistoryWithContact(
    String userId,
    String contactId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('callLogs')
          .where('callerId', isEqualTo: userId)
          .where('receiverId', isEqualTo: contactId)
          .orderBy('timestamp', descending: true)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) => CallLog.fromFirestore(doc)).toList();
    } catch (e) {
      developer.log(
        'Error getting call history with contact: $e',
        name: 'CallService',
        error: e,
      );
      return [];
    }
  }

  /// Get missed calls
  Future<List<CallLog>> getMissedCalls(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('callLogs')
          .where('callerId', isEqualTo: userId)
          .where('status', isEqualTo: 'missed')
          .orderBy('timestamp', descending: true)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) => CallLog.fromFirestore(doc)).toList();
    } catch (e) {
      developer.log(
        'Error getting missed calls: $e',
        name: 'CallService',
        error: e,
      );
      return [];
    }
  }

  /// Delete a call log
  Future<void> deleteCallLog(String callLogId) async {
    try {
      await _firestore.collection('callLogs').doc(callLogId).delete();
      developer.log('Call log deleted: $callLogId', name: 'CallService');
    } catch (e) {
      developer.log(
        'Error deleting call log: $e',
        name: 'CallService',
        error: e,
      );
      rethrow;
    }
  }
}
