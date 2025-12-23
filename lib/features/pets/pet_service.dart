import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pet_model.dart';

class PetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }
    return user.uid;
  }

  // 🔹 GET PETS
  Stream<List<Pet>> getPets() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('pets')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();

            return Pet(
              id: doc.id,
              name: data['name'] ?? '',
              type: data['type'] ?? '',
              breed: data['breed'] ?? '',
              dob: (data['dob'] as Timestamp).toDate(), // ✅ FIXED
            );
          }).toList();
        });
  }

  // 🔹 ADD PET
  Future<void> addPet(Pet pet) async {
    await _firestore.collection('users').doc(_uid).collection('pets').add({
      'name': pet.name,
      'type': pet.type,
      'breed': pet.breed,
      'dob': Timestamp.fromDate(pet.dob), // ✅ Correct
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 🔹 DELETE PET (with vaccinations)
  Future<void> deletePet(String petId) async {
    final petRef = _firestore
        .collection('users')
        .doc(_uid)
        .collection('pets')
        .doc(petId);

    final vaccinations = await petRef.collection('vaccinations').get();
    for (final doc in vaccinations.docs) {
      await doc.reference.delete();
    }

    await petRef.delete();
  }
}
