import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:developer' as developer;
import 'call_service.dart';
import 'group_service.dart';
import 'messaging_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// INTEGRATION GUIDE FOR CALLING FUNCTIONALITY
///
/// This file demonstrates how to integrate call logging into your UI screens.
/// Use these patterns in your VideoCallScreen and AudioCallScreen classes.

// ============================================================================
// PART 1: Enhanced VideoCallScreen with Call Logging
// ============================================================================

class IntegratedVideoCallScreen extends StatefulWidget {
  final String recipientId;
  final String? recipientName;
  final bool isGroupCall;
  final String? groupId;

  const IntegratedVideoCallScreen({
    super.key,
    required this.recipientId,
    this.recipientName,
    this.isGroupCall = false,
    this.groupId,
  });

  @override
  State<IntegratedVideoCallScreen> createState() =>
      _IntegratedVideoCallScreenState();
}

class _IntegratedVideoCallScreenState extends State<IntegratedVideoCallScreen> {
  bool _isMuted = false;
  bool _isCameraOn = true;
  bool _isSpeakerOn = true;
  bool _isScreenSharing = false;
  int _callDuration = 0;
  late Timer _timer;

  // Call logging variables
  final CallService _callService = CallService();
  String? _callLogId;

  @override
  void initState() {
    super.initState();
    _logCallStart();
    _startCallTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    _logCallEnd();
    super.dispose();
  }

  /// Log call start when screen loads
  void _logCallStart() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      if (widget.isGroupCall && widget.groupId != null) {
        // Log group call
        _callLogId = await _callService.logGroupCall(
          groupId: widget.groupId!,
          callType: 'video',
          callerName: currentUser.displayName ?? 'Unknown',
        );
      } else {
        // Log one-to-one call
        _callLogId = await _callService.logOneToOneCall(
          receiverId: widget.recipientId,
          receiverName: widget.recipientName ?? 'Unknown',
          callType: 'video',
          callerName: currentUser.displayName ?? 'Unknown',
        );
      }

      developer.log(
        'Video call logged with ID: $_callLogId',
        name: 'IntegratedVideoCallScreen',
      );
    } catch (e) {
      developer.log(
        'Error logging video call: $e',
        name: 'IntegratedVideoCallScreen',
        error: e,
      );
    }
  }

  /// Log call end when call disconnects
  void _logCallEnd() async {
    if (_callLogId == null) return;

    try {
      await _callService.updateCallDuration(_callLogId!, _callDuration);
      developer.log(
        'Video call duration logged: $_callDuration seconds',
        name: 'IntegratedVideoCallScreen',
      );
    } catch (e) {
      developer.log(
        'Error logging call duration: $e',
        name: 'IntegratedVideoCallScreen',
        error: e,
      );
    }
  }

  void _startCallTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _callDuration++);
      }
    });
  }

  String _formatDuration(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _endCall() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Colors.blue[300]!, Colors.blue[700]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    widget.recipientName ?? 'User',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Full HD Video Call - ${_formatDuration(_callDuration)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Wrap(
                spacing: 16,
                children: [
                  FloatingActionButton(
                    backgroundColor: _isMuted ? Colors.red : Colors.grey[700],
                    onPressed: () => setState(() => _isMuted = !_isMuted),
                    child: Icon(
                      _isMuted ? Icons.mic_off : Icons.mic,
                      color: Colors.white,
                    ),
                  ),
                  FloatingActionButton(
                    backgroundColor: _isCameraOn
                        ? Colors.grey[700]
                        : Colors.red,
                    onPressed: () => setState(() => _isCameraOn = !_isCameraOn),
                    child: Icon(
                      _isCameraOn ? Icons.videocam : Icons.videocam_off,
                      color: Colors.white,
                    ),
                  ),
                  FloatingActionButton(
                    backgroundColor: _isSpeakerOn
                        ? Colors.grey[700]
                        : Colors.red,
                    onPressed: () =>
                        setState(() => _isSpeakerOn = !_isSpeakerOn),
                    child: Icon(
                      _isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                      color: Colors.white,
                    ),
                  ),
                  FloatingActionButton(
                    backgroundColor: _isScreenSharing
                        ? Colors.blue
                        : Colors.grey[700],
                    onPressed: () =>
                        setState(() => _isScreenSharing = !_isScreenSharing),
                    child: const Icon(Icons.screen_share, color: Colors.white),
                  ),
                  FloatingActionButton(
                    backgroundColor: Colors.red,
                    onPressed: _endCall,
                    child: const Icon(Icons.call_end, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '🔴 FULL HD (1080p)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PART 2: Enhanced AudioCallScreen with Call Logging
// ============================================================================

class IntegratedAudioCallScreen extends StatefulWidget {
  final String recipientId;
  final String? recipientName;
  final bool isGroupCall;
  final String? groupId;

  const IntegratedAudioCallScreen({
    super.key,
    required this.recipientId,
    this.recipientName,
    this.isGroupCall = false,
    this.groupId,
  });

  @override
  State<IntegratedAudioCallScreen> createState() =>
      _IntegratedAudioCallScreenState();
}

class _IntegratedAudioCallScreenState extends State<IntegratedAudioCallScreen> {
  bool _isMuted = false;
  bool _isSpeakerOn = true;
  int _callDuration = 0;
  late Timer _timer;

  // Call logging variables
  final CallService _callService = CallService();
  String? _callLogId;

  @override
  void initState() {
    super.initState();
    _logCallStart();
    _startCallTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    _logCallEnd();
    super.dispose();
  }

  /// Log call start
  void _logCallStart() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      if (widget.isGroupCall && widget.groupId != null) {
        _callLogId = await _callService.logGroupCall(
          groupId: widget.groupId!,
          callType: 'voice',
          callerName: currentUser.displayName ?? 'Unknown',
        );
      } else {
        _callLogId = await _callService.logOneToOneCall(
          receiverId: widget.recipientId,
          receiverName: widget.recipientName ?? 'Unknown',
          callType: 'voice',
          callerName: currentUser.displayName ?? 'Unknown',
        );
      }

      developer.log(
        'Voice call logged with ID: $_callLogId',
        name: 'IntegratedAudioCallScreen',
      );
    } catch (e) {
      developer.log(
        'Error logging voice call: $e',
        name: 'IntegratedAudioCallScreen',
        error: e,
      );
    }
  }

  /// Log call end
  void _logCallEnd() async {
    if (_callLogId == null) return;

    try {
      await _callService.updateCallDuration(_callLogId!, _callDuration);
      developer.log(
        'Voice call duration logged: $_callDuration seconds',
        name: 'IntegratedAudioCallScreen',
      );
    } catch (e) {
      developer.log(
        'Error logging call duration: $e',
        name: 'IntegratedAudioCallScreen',
        error: e,
      );
    }
  }

  void _startCallTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _callDuration++);
      }
    });
  }

  String _formatDuration(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _endCall() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a1a),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 80),
            child: Column(
              children: [
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.green[300]!, Colors.green[700]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 100,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  widget.recipientName ?? 'User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Phone number',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 24),
                Text(
                  _formatDuration(_callDuration),
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Full HD Audio Call • Connected',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 60),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _isMuted = !_isMuted),
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isMuted ? Colors.red : Colors.grey[800],
                    ),
                    child: Icon(
                      _isMuted ? Icons.mic_off : Icons.mic,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isSpeakerOn ? Colors.blue : Colors.red,
                    ),
                    child: Icon(
                      _isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _endCall,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red,
                    ),
                    child: const Icon(
                      Icons.call_end,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PART 3: Call History Screen - Display Recent Calls
// ============================================================================

class CallHistoryScreen extends StatefulWidget {
  const CallHistoryScreen({super.key});

  @override
  State<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends State<CallHistoryScreen> {
  final CallService _callService = CallService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return const Scaffold(body: Center(child: Text('Not authenticated')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Call History')),
      body: StreamBuilder<List<CallLog>>(
        stream: _callService.getCallLogsStream(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No call history'));
          }

          final calls = snapshot.data!;

          return ListView.builder(
            itemCount: calls.length,
            itemBuilder: (context, index) {
              final call = calls[index];

              return ListTile(
                leading: Icon(
                  call.callType == 'video' ? Icons.videocam : Icons.phone,
                  color: call.status == 'missed' ? Colors.red : Colors.green,
                ),
                title: Text(
                  call.receiverName ?? call.groupId ?? 'Unknown',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${call.timestamp.toString().split('.')[0]} • ${call.callType}',
                ),
                trailing: Chip(
                  label: Text(
                    call.status,
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: call.status == 'missed'
                      ? Colors.red.shade100
                      : Colors.green.shade100,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================================
// PART 4: Usage in Home Screen Buttons
// ============================================================================

/// Example of how to integrate call logging into your Home Screen buttons:

class HomeScreenCallIntegration extends StatelessWidget {
  const HomeScreenCallIntegration({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    const recipientId = 'target_user_id'; // Get this from UI selection
    const recipientName = 'Mom'; // Get this from contacts

    return Scaffold(
      appBar: AppBar(title: const Text('Family Calling')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Video Call Button with Call Logging
            SizedBox(
              width: 280,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: currentUser != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => IntegratedVideoCallScreen(
                              recipientId: recipientId,
                              recipientName: recipientName,
                              isGroupCall: false,
                            ),
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.videocam, size: 28, color: Colors.white),
                label: const Text(
                  'Video Call',
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              ),
            ),
            const SizedBox(height: 20),

            // Voice Call Button with Call Logging
            SizedBox(
              width: 280,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: currentUser != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => IntegratedAudioCallScreen(
                              recipientId: recipientId,
                              recipientName: recipientName,
                              isGroupCall: false,
                            ),
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.phone, size: 28, color: Colors.white),
                label: const Text(
                  'Voice Call',
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ),
            const SizedBox(height: 20),

            // Call History Button
            SizedBox(
              width: 280,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CallHistoryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.history, size: 28, color: Colors.white),
                label: const Text(
                  'Call History',
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PART 5: Group Messaging Integration Example
// ============================================================================

/// Example of sending group messages:

Future<void> exampleGroupMessaging() async {
  final messagingService = MessagingService();
  final groupService = GroupService();

  // Create a group
  final groupId = await groupService.createGroup(
    groupName: 'Family Chat',
    memberIds: ['user_id_1', 'user_id_2', 'user_id_3'],
    description: 'Family group chat',
  );

  // Get user groups
  final userGroups = await groupService.fetchUserGroups('current_user_id');
  developer.log(
    'User is in ${userGroups.length} groups',
    name: 'GroupMessagingExample',
  );

  // Send a message to the group
  await messagingService.sendGroupMessage('Hello family!', groupId, 'John');

  // Get group messages in real-time
  final stream = messagingService.getGroupMessagesStream(groupId);
  stream.listen((snapshot) {
    developer.log(
      'New group message: ${snapshot.docs.length} messages',
      name: 'GroupMessagingExample',
    );
  });
}
