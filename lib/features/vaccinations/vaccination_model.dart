class Vaccination {
  final String id;
  final String petId;
  final String name;
  final int intervalMonths;
  final DateTime lastDate;
  final DateTime nextDueDate;

  Vaccination({
    required this.id,
    required this.petId,
    required this.name,
    required this.intervalMonths,
    required this.lastDate,
    required this.nextDueDate,
  });

  factory Vaccination.fromFirestore(
    String id,
    String petId,
    Map<String, dynamic> data,
  ) {
    return Vaccination(
      id: id,
      petId: petId,
      name: data['name'],
      intervalMonths: data['intervalMonths'],
      lastDate: data['lastDate'].toDate(),
      nextDueDate: data['nextDueDate'].toDate(),
    );
  }

  /// ✅ NO userId parameter here
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'intervalMonths': intervalMonths,
      'lastDate': lastDate,
      'nextDueDate': nextDueDate,
    };
  }
}
