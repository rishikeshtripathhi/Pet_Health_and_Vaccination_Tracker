import 'package:flutter/material.dart';
import '../vaccinations/vaccination_list_screen.dart';
import '../vaccinations/vaccination_filter.dart';

class PetDetailScreen extends StatelessWidget {
  final String petId;
  final String petName;
  final VaccinationFilter? vaccinationFilter;

  const PetDetailScreen({
    super.key,
    required this.petId,
    required this.petName,
    this.vaccinationFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(petName)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: const Icon(Icons.vaccines, color: Colors.teal),
            title: const Text('Vaccinations'),
            subtitle: const Text('View vaccination schedule'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VaccinationListScreen(
                    petId: petId,
                    filter: vaccinationFilter ?? VaccinationFilter.all,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
