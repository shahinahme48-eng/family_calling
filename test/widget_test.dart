// Family Calling app tests

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:family_calling/main.dart';

void main() {
  testWidgets('Login screen displays phone number input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FamilyCallingApp());

    // Verify login screen is displayed
    expect(find.text('Family Calling'), findsOneWidget);
    expect(find.text('Enter Your Phone Number'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Login with phone number navigates to main screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FamilyCallingApp());

    // Enter phone number
    await tester.enterText(find.byType(TextField), '8001234567');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Verify main screen is displayed
    expect(find.text('Chats'), findsOneWidget);
    expect(find.text('Calls'), findsOneWidget);
    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Chats page displays groups and individual chats', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FamilyCallingApp());

    // Login
    await tester.enterText(find.byType(TextField), '8001234567');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Verify chats are displayed
    expect(find.text('Family Group'), findsOneWidget);
    expect(find.text('Mom'), findsOneWidget);
    expect(find.text('Dad'), findsOneWidget);
  });

  testWidgets('Video call button in calls tab exists', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FamilyCallingApp());

    // Login
    await tester.enterText(find.byType(TextField), '8001234567');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Tap on Calls tab
    await tester.tap(find.byIcon(Icons.call));
    await tester.pump();

    // Verify video and audio call buttons
    expect(find.text('Video Call'), findsOneWidget);
    expect(find.text('Audio Call'), findsOneWidget);
  });

  testWidgets('Contacts page shows family members with phone numbers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FamilyCallingApp());

    // Login
    await tester.enterText(find.byType(TextField), '8001234567');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Tap on Contacts tab
    await tester.tap(find.byIcon(Icons.people));
    await tester.pump();

    // Verify contacts are displayed
    expect(find.text('Mom'), findsWidgets);
    expect(find.text('Available'), findsWidgets);
  });

  testWidgets('Settings page displays HD video quality option', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FamilyCallingApp());

    // Login
    await tester.enterText(find.byType(TextField), '8001234567');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Tap on Settings tab
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pump();

    // Verify settings options
    expect(find.text('Your Profile'), findsOneWidget);
    expect(find.text('Full HD (1080p)'), findsOneWidget);
    expect(find.text('Video Calls'), findsOneWidget);
  });

  testWidgets('Chat allows text message sending', (WidgetTester tester) async {
    await tester.pumpWidget(const FamilyCallingApp());

    // Login
    await tester.enterText(find.byType(TextField), '8001234567');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Tap on a chat
    await tester.tap(find.text('Mom'));
    await tester.pumpAndSettle();

    // Type and send message
    await tester.enterText(find.byType(TextField).last, 'Hello!');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();

    // Verify message appears
    expect(find.text('Hello!'), findsWidgets);
  });

  testWidgets('File sharing menu appears when attach button is pressed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FamilyCallingApp());

    // Login
    await tester.enterText(find.byType(TextField), '8001234567');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Tap on a chat
    await tester.tap(find.text('Mom'));
    await tester.pumpAndSettle();

    // Tap attach button
    await tester.tap(find.byIcon(Icons.attach_file));
    await tester.pump();

    // Verify file sharing options appear
    expect(find.text('Image'), findsOneWidget);
    expect(find.text('Document'), findsOneWidget);
    expect(find.text('File'), findsOneWidget);
  });
}
