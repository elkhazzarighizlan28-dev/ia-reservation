import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  User get user => FirebaseAuth.instance.currentUser!;

  DocumentReference<Map<String, dynamic>> get _doc =>
      FirebaseFirestore.instance.collection('users').doc(user.uid);

  Future<String> getNom() async {
    final snap = await _doc.get();
    return snap.data()?['nom'] ?? '';
  }

  Future<void> updateNom(String nom) async {
    await _doc.update({'nom': nom});
    await user.updateDisplayName(nom);
  }
}
