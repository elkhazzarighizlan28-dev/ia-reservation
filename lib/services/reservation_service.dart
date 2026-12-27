import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReservationService {
  final _col = FirebaseFirestore.instance.collection('reservations');
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Stream<QuerySnapshot<Map<String, dynamic>>> mesReservations() =>
      _col.where('userId', isEqualTo: _uid).snapshots();

  Future<void> reserver(String salle, DateTime jour, int heure) {
    final date = '${jour.year}'
        '${jour.month.toString().padLeft(2, '0')}'
        '${jour.day.toString().padLeft(2, '0')}';
    // ID unique par salle, date et heure : pas de double réservation
    return _col.doc('${salle}_${date}_$heure').set({
      'userId': _uid,
      'salle': salle,
      'date': date,
      'heure': heure,
      'statut': 'en_attente',
      'dateCreation': FieldValue.serverTimestamp(),
    });
  }

  Future<void> annuler(String id) => _col.doc(id).delete();
}
