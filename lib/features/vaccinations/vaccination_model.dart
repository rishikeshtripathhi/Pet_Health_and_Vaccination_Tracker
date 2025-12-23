import 'package:cloud_firestore/cloud_firestore.dart';

class Vaccination {
  final String id;
  final String name;
  final DateTime lastDate;
  final int intervalMonths;
  final DateTime nextDueDate;

  Vaccination({
    required this.id,
    required this.name,
    required this.lastDate,
    required this.intervalMonths,
    required this.nextDueDate,
  });

  factory Vaccination.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final Timestamp lastTs = data['lastDate'];
    final Timestamp nextTs = data['nextDueDate'];

    return Vaccination(
      id: doc.id,
      name: data['name'] ?? '',
      lastDate: lastTs.toDate(),
      intervalMonths: data['intervalMonths'] ?? 0,
      nextDueDate: nextTs.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'lastDate': Timestamp.fromDate(lastDate),
      'intervalMonths': intervalMonths,
      'nextDueDate': Timestamp.fromDate(nextDueDate),
    };
  }
}
