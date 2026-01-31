import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/contact.dart';

class ContactService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get stream of contacts for current user
  Stream<List<Contact>> getContacts() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('contacts')
        .where('uid', isEqualTo: currentUser.uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Contact.fromFirestore(doc))
              .toList();
        });
  }

  // Add a new contact
  Future<void> addContact(Contact contact) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('User not authenticated');
    }

    final contactWithUid = Contact(
      id: contact.id,
      name: contact.name,
      phoneNumber: contact.phoneNumber,
      uid: currentUser.uid,
      avatarType: contact.avatarType,
    );

    await _firestore.collection('contacts').add(contactWithUid.toFirestore());
  }

  // Update an existing contact
  Future<void> updateContact(Contact contact) async {
    await _firestore
        .collection('contacts')
        .doc(contact.id)
        .update(contact.toFirestore());
  }

  // Delete a contact
  Future<void> deleteContact(String contactId) async {
    await _firestore.collection('contacts').doc(contactId).delete();
  }
}
