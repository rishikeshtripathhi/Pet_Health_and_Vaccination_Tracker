import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'vaccination_model.dart';

class VaccinationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// ADD VACCINATION
  Future<void> addVaccination(String petId, Vaccination vaccination) async {
    final userId = _auth.currentUser!.uid;

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .doc(petId)
        .collection('vaccinations')
        .add(vaccination.toMap());
  }

  /// UPDATE VACCINATION
  Future<void> updateVaccination(String petId, Vaccination vaccination) async {
    final userId = _auth.currentUser!.uid;

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .doc(petId)
        .collection('vaccinations')
        .doc(vaccination.id)
        .update(vaccination.toMap());
  }

  /// DELETE VACCINATION
  Future<void> deleteVaccination(String petId, String vaccinationId) async {
    final userId = _auth.currentUser!.uid;

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .doc(petId)
        .collection('vaccinations')
        .doc(vaccinationId)
        .delete();
  }

  /// GET VACCINATIONS FOR ONE PET
  Stream<List<Vaccination>> getVaccinations(String petId) {
    final userId = _auth.currentUser!.uid;

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .doc(petId)
        .collection('vaccinations')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Vaccination.fromFirestore(doc.id, petId, doc.data()),
              )
              .toList(),
        );
  }

  /// GET ALL VACCINATIONS FROM ALL PETS
  Stream<List<Vaccination>> getAllVaccinations() {
    final userId = _auth.currentUser!.uid;

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .snapshots()
        .asyncMap((petsSnapshot) async {
          List<Vaccination> allVaccinations = [];

          for (var petDoc in petsSnapshot.docs) {
            final vaccinesSnapshot = await petDoc.reference
                .collection('vaccinations')
                .get();

            for (var v in vaccinesSnapshot.docs) {
              allVaccinations.add(
                Vaccination.fromFirestore(v.id, petDoc.id, v.data()),
              );
            }
          }

          return allVaccinations;
        });
  }
}
