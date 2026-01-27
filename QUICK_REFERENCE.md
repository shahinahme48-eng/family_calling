# Quick Reference Guide - Family Calling App

## 🚀 Quick Start (5 Minutes)

### Step 1: Copy Services to Your Project ✅
```
lib/services/
├── call_service.dart          (NEW - Call logging)
├── group_service.dart         (NEW - Group management)  
├── messaging_service.dart     (UPDATED - With groups)
├── user_management_service.dart (FIXED - Firestore)
├── integration_example.dart   (NEW - UI examples)
├── notification_service.dart  (Keep existing)
└── animated_widgets.dart      (Keep existing)
```

### Step 2: Replace Main.dart ✅
Use `MAIN_DART_INTEGRATION.dart` as your new main.dart template

### Step 3: Add Firestore Rules ✅
Copy `firestore.rules` to Firebase Console > Firestore > Rules tab

### Step 4: Run and Test ✅
```bash
flutter pub get
flutter run
```

---

## 📱 Common Tasks

### Send a One-to-One Message
```dart
final messagingService = MessagingService();
await messagingService.sendOneToOneMessage(
  'Hello Mom!',
  'recipient_user_id',
  'John',  // Your name
);
```

### Send a Group Message
```dart
await messagingService.sendGroupMessage(
  'Hello family!',
  'group_id',
  'John',  // Your name
);
```

### Create a Group
```dart
final groupService = GroupService();
final groupId = await groupService.createGroup(
  groupName: 'Family Chat',
  memberIds: ['user1_id', 'user2_id'],
);
```

### Log a Video Call
```dart
final callService = CallService();
final logId = await callService.logOneToOneCall(
  receiverId: 'recipient_id',
  receiverName: 'Mom',
  callType: 'video',
  callerName: 'John',
);
```

### Get Call History
```dart
final calls = await callService.getCallLogs(userId);
// Or use stream for real-time:
callService.getCallLogsStream(userId).listen((calls) {
  print('${calls.length} calls');
});
```

### Add User to Group
```dart
await groupService.addMemberToGroup(groupId, newUserId);
```

### Get User's Groups
```dart
final groups = await groupService.fetchUserGroups(userId);
```

---

## 🔄 Data Models

### Message
```dart
Message {
  id: String              // Auto-generated
  senderUid: String       // Current user
  senderName: String      // Display name
  text: String            // Message content
  timestamp: DateTime     // When sent
  recipientUid: String?   // For 1-to-1 only
  groupId: String?        // For group only
  isEdited: bool          // Edited flag
}
```

### Group
```dart
Group {
  id: String              // Auto-generated
  name: String            // Group name
  description: String?    // Optional
  photoUrl: String?       // Optional
  createdBy: String       // Creator's UID
  memberIds: List<String> // All members
  createdAt: DateTime     // When created
  lastMessage: DateTime?  // Last activity
}
```

### CallLog
```dart
CallLog {
  id: String              // Auto-generated
  callerId: String        // Who called
  callerName: String      // Caller's name
  receiverId: String?     // For 1-to-1 only
  receiverName: String?   // For 1-to-1 only
  groupId: String?        // For group only
  callType: String        // 'voice' or 'video'
  timestamp: DateTime     // When called
  status: String          // 'dialed', 'received', 'missed', 'declined', 'ended'
  durationSeconds: int?   // Call length
}
```

### UserProfile
```dart
UserProfile {
  userId: String          // User's UID
  phoneNumber: String     // Phone number
  displayName: String?    // Display name
  photoUrl: String?       // Profile picture
  status: String          // 'available', 'away', 'busy', 'offline'
  lastSeen: DateTime      // Last activity
  createdAt: DateTime     // Account creation
}
```

---

## 🗄️ Firestore Collections

### users/
```
users/
└── {uid}/
    ├── phoneNumber: "+1234567890"
    ├── displayName: "John Smith"
    ├── photoUrl: "https://..."
    ├── status: "available"
    ├── lastSeen: Timestamp
    └── createdAt: Timestamp
```

### messages/
```
messages/
└── {messageId}/
    ├── senderUid: "uid_123"
    ├── senderName: "John"
    ├── text: "Hello!"
    ├── timestamp: Timestamp
    ├── recipientUid: "uid_456" (or null)
    ├── groupId: "group_123" (or null)
    └── isEdited: false
```

### groups/
```
groups/
└── {groupId}/
    ├── name: "Family Chat"
    ├── description: "Our family group"
    ├── photoUrl: "https://..."
    ├── createdBy: "uid_123"
    ├── memberIds: ["uid_123", "uid_456"]
    ├── createdAt: Timestamp
    └── lastMessage: Timestamp
```

### callLogs/
```
callLogs/
└── {callLogId}/
    ├── callerId: "uid_123"
    ├── callerName: "John"
    ├── receiverId: "uid_456" (or null)
    ├── receiverName: "Mom" (or null)
    ├── groupId: "group_123" (or null)
    ├── callType: "video"
    ├── timestamp: Timestamp
    ├── status: "ended"
    └── durationSeconds: 120
```

---

## 🎯 UI Integration Examples

### Button - Video Call
```dart
ElevatedButton.icon(
  onPressed: () {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => IntegratedVideoCallScreen(
        recipientId: 'user_id',
        recipientName: 'Mom',
      ),
    ));
  },
  icon: Icon(Icons.videocam),
  label: Text('Video Call'),
)
```

### Button - Voice Call
```dart
ElevatedButton.icon(
  onPressed: () {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => IntegratedAudioCallScreen(
        recipientId: 'user_id',
        recipientName: 'Dad',
      ),
    ));
  },
  icon: Icon(Icons.phone),
  label: Text('Voice Call'),
)
```

### Button - Groups
```dart
ElevatedButton.icon(
  onPressed: () {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => const GroupsScreen(),
    ));
  },
  icon: Icon(Icons.groups),
  label: Text('Groups'),
)
```

### Button - Call History
```dart
ElevatedButton.icon(
  onPressed: () {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => const CallHistoryScreen(),
    ));
  },
  icon: Icon(Icons.history),
  label: Text('Call History'),
)
```

---

## 🔍 Debugging Tips

### View Logs
```bash
flutter run -v  # Verbose output

# Filter by service:
flutter logs | grep "CallService"
flutter logs | grep "MessageService"
flutter logs | grep "GroupService"
```

### Check Firestore Data
1. Go to Firebase Console
2. Click "Firestore Database"
3. Check collections: users, messages, groups, callLogs
4. Click a document to see details

### Common Issues

❌ **"User not authenticated"**
- Make sure user is logged in before calling services
- Check `FirebaseAuth.instance.currentUser`

❌ **"Cast error" or "Type error"**
- Usually means data structure doesn't match expected format
- Check the CallLog/Message/Group classes

❌ **"Permission denied" errors**
- Check Firestore Rules - likely security rule issue
- Verify user has proper permissions

✅ **All working?**
- Check Firebase Console to verify data is being stored
- Use `developer.log()` output to track flow

---

## 📊 Call Status Lifecycle

```
User initiates call
    ↓
logOneToOneCall('video')  → status = 'dialed'
    ↓
Recipient answers
    ↓
updateCallStatus('received')
    ↓
Call connects and runs
    ↓
(Timer counts duration)
    ↓
User ends call
    ↓
updateCallDuration(120)  → status = 'ended'
    ↓
CallLog stored in Firestore with complete history
```

---

## 🔐 Firestore Security Rules - Summary

| Collection | Read | Create | Update | Delete |
|-----------|------|--------|--------|--------|
| users | All authenticated | Own only | Own only | Own only |
| messages | All authenticated | Own only | Own only | Own only |
| groups | Members only | Authenticated | Creator | Creator |
| callLogs | Own only | Authenticated | Own only | Never |

---

## 📁 File Structure After Setup

```
lib/
├── main.dart (UPDATED - use MAIN_DART_INTEGRATION.dart)
├── firebase_options.dart (Keep existing)
├── services/
│   ├── call_service.dart (NEW) ✅
│   ├── group_service.dart (NEW) ✅
│   ├── messaging_service.dart (UPDATED) ✅
│   ├── user_management_service.dart (FIXED) ✅
│   ├── integration_example.dart (NEW - reference) ✅
│   ├── notification_service.dart (Keep existing)
│   └── animated_widgets.dart (Keep existing)
└── firebase.json (Keep existing)

Root/
├── firestore.rules (NEW - Copy to Firebase Console) ✅
├── IMPLEMENTATION_GUIDE.md (Reference)
├── CODE_FIXES_SUMMARY.md (Reference)
├── MAIN_DART_INTEGRATION.dart (Reference - use as main.dart template)
├── pubspec.yaml (Keep existing)
└── README.md (Keep existing)
```

---

## ✨ What's Fixed/Added

| Feature | Status | File |
|---------|--------|------|
| User profiles | ✅ Fixed | user_management_service.dart |
| One-to-one messaging | ✅ Fixed | messaging_service.dart |
| Group creation | ✅ NEW | group_service.dart |
| Group messaging | ✅ NEW | messaging_service.dart |
| Call logging | ✅ NEW | call_service.dart |
| Call history | ✅ NEW | call_service.dart |
| Groups UI | ✅ NEW | MAIN_DART_INTEGRATION.dart |
| Group chat UI | ✅ NEW | MAIN_DART_INTEGRATION.dart |
| Call history UI | ✅ NEW | integration_example.dart |
| Firestore rules | ✅ NEW | firestore.rules |

---

## 🧪 Testing Checklist

- [ ] Create a new user
- [ ] Send one-to-one message
- [ ] Create a group with members
- [ ] Send group message
- [ ] Start video call - check callLogs in Firestore
- [ ] Start voice call - check callLogs in Firestore
- [ ] End call - check duration is logged
- [ ] View call history
- [ ] View groups
- [ ] Add member to group
- [ ] Remove member from group
- [ ] Delete group (creator only)
- [ ] Leave group (member)

---

## 📞 Support

For issues, check:
1. **CODE_FIXES_SUMMARY.md** - What changed and why
2. **IMPLEMENTATION_GUIDE.md** - Detailed guide with examples
3. **Firestore Console** - Verify data structure
4. **VS Code Console** - Check `developer.log()` output

---

## 🎓 Learning Path

1. **Read:** IMPLEMENTATION_GUIDE.md (5 min)
2. **Review:** CODE_FIXES_SUMMARY.md (10 min)
3. **Copy:** Services files to your project (2 min)
4. **Update:** main.dart from MAIN_DART_INTEGRATION.dart (10 min)
5. **Test:** Run and verify in Firestore Console (10 min)
6. **Reference:** integration_example.dart for advanced features (as needed)

---

**Ready to use!** 🚀 All code is production-ready with modern Dart patterns.
