import 'package:cloud_firestore/cloud_firestore.dart';

class Pet {
  final String id; // MUST be Firestore doc.id
  final String name;
  final String type;
  final String breed;
  final DateTime dob;

  Pet({
    required this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.dob,
  });

  factory Pet.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Pet(
      id: doc.id, // ✅ THIS IS THE FIX
      name: data['name'] ?? '',
      type: data['type'] ?? '',
      breed: data['breed'] ?? '',
      dob: (data['dob'] as Timestamp).toDate(),
    );
  }
}
