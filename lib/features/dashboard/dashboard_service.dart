import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🐾 PET COUNT
  Stream<int> petCount(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  /// 📅 UPCOMING COUNT (SAFE VERSION)
  Stream<int> upcomingVaccinationsCount(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .snapshots()
        .asyncMap((petsSnapshot) async {
          int count = 0;
          final now = DateTime.now();

          for (var petDoc in petsSnapshot.docs) {
            final vaccSnapshot = await petDoc.reference
                .collection('vaccinations')
                .get();

            for (var vacc in vaccSnapshot.docs) {
              final data = vacc.data();
              final due = (data['nextDueDate'] as Timestamp).toDate();

              if (due.isAfter(now)) count++;
            }
          }

          return count;
        });
  }

  /// ⚠️ OVERDUE COUNT (SAFE VERSION)
  Stream<int> overdueVaccinationsCount(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .snapshots()
        .asyncMap((petsSnapshot) async {
          int count = 0;
          final now = DateTime.now();

          for (var petDoc in petsSnapshot.docs) {
            final vaccSnapshot = await petDoc.reference
                .collection('vaccinations')
                .get();

            for (var vacc in vaccSnapshot.docs) {
              final data = vacc.data();
              final due = (data['nextDueDate'] as Timestamp).toDate();

              if (due.isBefore(now)) count++;
            }
          }

          return count;
        });
  }

  /// ⏰ NEXT VACCINE BANNER
  Stream<Map<String, dynamic>?> nextVaccination(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('pets')
        .snapshots()
        .asyncMap((petsSnapshot) async {
          DateTime? nearestDate;
          Map<String, dynamic>? result;

          for (var petDoc in petsSnapshot.docs) {
            final vaccSnapshot = await petDoc.reference
                .collection('vaccinations')
                .get();

            for (var vacc in vaccSnapshot.docs) {
              final data = vacc.data();
              final due = (data['nextDueDate'] as Timestamp).toDate();

              if (nearestDate == null || due.isBefore(nearestDate)) {
                nearestDate = due;
                result = {
                  "name": data['name'],
                  "pet": petDoc['name'],
                  "date": due,
                };
              }
            }
          }

          return result;
        });
  }
}
