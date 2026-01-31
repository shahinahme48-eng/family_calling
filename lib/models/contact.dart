import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum AvatarType { father, mother, brother, sister, other }

class Contact {
  final String id;
  final String name;
  final String phoneNumber;
  final String? uid;
  final AvatarType avatarType;

  Contact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.uid,
    this.avatarType = AvatarType.other,
  });

  // Factory constructor for creating a new Contact object from a Firestore document
  factory Contact.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Contact(
      id: doc.id,
      name: data["name"],
      phoneNumber: data["phoneNumber"],
      uid: data["uid"],
      avatarType: AvatarType.values.firstWhere(
        (e) => e.toString() == 'AvatarType.${data["avatarType"] ?? "other"}',
        orElse: () => AvatarType.other,
      ),
    );
  }

  // Method to convert a Contact object into a Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      "name": name,
      "phoneNumber": phoneNumber,
      "uid": uid,
      "avatarType": avatarType.toString().split('.').last,
    };
  }

  IconData get avatarIcon {
    switch (avatarType) {
      case AvatarType.father:
        return Icons.person;
      case AvatarType.mother:
        return Icons.person;
      case AvatarType.brother:
        return Icons.person;
      case AvatarType.sister:
        return Icons.person;
      case AvatarType.other:
        return Icons.person;
    }
  }

  List<Color> get avatarColors {
    switch (avatarType) {
      case AvatarType.father:
        return [const Color(0xFF4A90E2), const Color(0xFF357ABD)]; // Blue
      case AvatarType.mother:
        return [const Color(0xFFFF6B9D), const Color(0xFFE84A8A)]; // Pink
      case AvatarType.brother:
        return [const Color(0xFF50C878), const Color(0xFF32A852)]; // Green
      case AvatarType.sister:
        return [const Color(0xFFFFA500), const Color(0xFFFF8C00)]; // Orange
      case AvatarType.other:
        return [const Color(0xFF9B59B6), const Color(0xFF8E44AD)]; // Purple
    }
  }
}
