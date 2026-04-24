import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pet_model.dart';

class PetService {
  final _firestore = FirebaseFirestore.instance;

  // 🐾 FETCH PETS
  Stream<List<Pet>> getPets() {
    final user = FirebaseAuth.instance.currentUser!;
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('pets')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Pet.fromFirestore(doc)).toList(),
        );
  }

  // ✏️ UPDATE PET
  Future<void> updatePet(String petId, Map<String, dynamic> data) async {
    final user = FirebaseAuth.instance.currentUser!;
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('pets')
        .doc(petId)
        .update(data);
  }

  // 🗑️ DELETE PET (CASCADE DELETE)
  Future<void> deletePet(String petId) async {
    final user = FirebaseAuth.instance.currentUser!;
    final petRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('pets')
        .doc(petId);

    // delete vaccinations
    final vaccinations = await petRef.collection('vaccinations').get();
    for (final doc in vaccinations.docs) {
      await doc.reference.delete();
    }

    await petRef.delete();
  }
}
