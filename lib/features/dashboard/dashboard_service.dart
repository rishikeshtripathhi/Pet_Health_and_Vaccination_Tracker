import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🐾 PET COUNT
  Stream<int> petCount(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .snapshots()
        .map((s) => s.docs.length);
  }

  // 📅 UPCOMING VACCINATIONS
  Stream<int> upcomingVaccinationsCount(String userId) {
    return _vaccinationCount(userId, upcoming: true);
  }

  // ⛔ OVERDUE VACCINATIONS
  Stream<int> overdueVaccinationsCount(String userId) {
    return _vaccinationCount(userId, upcoming: false);
  }

  // 🔒 INTERNAL LOGIC (SAFE & RELIABLE)
  Stream<int> _vaccinationCount(String userId, {required bool upcoming}) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .snapshots()
        .asyncMap((petSnapshot) async {
      int count = 0;
      final now = DateTime.now();

      for (final petDoc in petSnapshot.docs) {
        final vaccinationsSnapshot = await petDoc.reference
            .collection('vaccinations')
            .get();

        for (final v in vaccinationsSnapshot.docs) {
          final ts = v['nextDueDate'] as Timestamp;
          final dueDate = ts.toDate();

          if (upcoming && !dueDate.isBefore(now)) {
            count++;
          }

          if (!upcoming && dueDate.isBefore(now)) {
            count++;
          }
        }
      }
      return count;
    });
  }
}
