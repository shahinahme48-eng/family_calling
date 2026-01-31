# TODO: Combine All Code into lib/main.dart

## Task Overview
- Combine ALL code (Login, Home, Contacts, Chat, Profile) into single lib/main.dart file
- Fix ChatScreen UI: Wrap bottom input field in SafeArea with Padding(bottom: 20)
- Ensure Video Call and Voice Call icons are present in ChatScreen AppBar
- Provide full, error-free code for lib/main.dart

## Steps to Complete

### 1. Add All Required Imports
- [x] Add Firebase imports (core, auth, firestore, messaging)
- [x] Add Flutter imports (material, async, developer)
- [x] Add any other necessary imports

### 2. Add All Models
- [x] Add Contact model with AvatarType enum
- [x] Add Message model from MessagingService
- [x] Add Group model from GroupService
- [x] Add CallLog model if needed

### 3. Add All Services
- [x] Add ContactService class
- [x] Add MessagingService class
- [x] Add GroupService class
- [x] Add NotificationService class
- [x] Add CallService class (if exists)

### 4. Add All Widgets
- [x] Add StarLogo widget

### 5. Update Screen Classes
- [ ] Keep LoginScreen as is
- [ ] Keep MainScreen with tabs
- [ ] Replace ContactsScreen with advanced UI from contact_selection_screen.dart
- [ ] Update ChatScreen with SafeArea and Padding for input field
- [ ] Ensure Video Call and Voice Call icons in ChatScreen AppBar
- [ ] Keep ProfileScreen as is
- [ ] Keep VideoCallScreen and AudioCallScreen

### 6. Update Main Function and App Structure
- [ ] Ensure main() function initializes Firebase
- [ ] Keep FamilyCallingApp structure
- [ ] Update any navigation or routing as needed

### 7. Testing and Validation
- [ ] Verify all imports are correct
- [ ] Check for any missing dependencies
- [ ] Ensure no syntax errors
- [ ] Test basic functionality

## Files to Consolidate
- lib/models/contact.dart
- lib/services/contact_service.dart
- lib/services/messaging_service.dart
- lib/services/group_service.dart
- lib/services/notification_service.dart
- lib/widgets/star_logo.dart
- lib/screens/contact_selection_screen.dart (for ContactsScreen UI)
- Current lib/main.dart (base structure)
