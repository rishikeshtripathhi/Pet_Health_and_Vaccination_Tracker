import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'vaccination_model.dart';

class VaccinationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> addVaccination(String petId, Vaccination vaccination) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('pets')
        .doc(petId)
        .collection('vaccinations')
        .add({
        ...vaccination.toMap(),

        // ✅ REQUIRED FOR DASHBOARD QUERIES
        'userId': _uid,
      });
  }

  Stream<List<Vaccination>> getVaccinations(String petId) {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('pets')
        .doc(petId)
        .collection('vaccinations')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Vaccination.fromFirestore(doc))
              .toList();
        });
  }
}
