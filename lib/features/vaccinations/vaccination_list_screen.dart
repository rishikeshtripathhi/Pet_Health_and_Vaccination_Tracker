import 'package:flutter/material.dart';
import 'vaccination_model.dart';
import 'vaccination_service.dart';
import 'add_vaccination_screen.dart';

class VaccinationListScreen extends StatelessWidget {
  final String petId;

  const VaccinationListScreen({super.key, required this.petId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vaccinations')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddVaccinationScreen(petId: petId),
            ),
          );
        },
      ),

      // ✅ TYPED StreamBuilder — THIS IS THE FIX
      body: StreamBuilder<List<Vaccination>>(
        stream: VaccinationService().getVaccinations(petId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final vaccinations = snapshot.data ?? [];

          if (vaccinations.isEmpty) {
            return const Center(
              child: Text(
                'No vaccinations added yet',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vaccinations.length,
            itemBuilder: (context, index) {
              return _vaccinationCard(vaccinations[index]);
            },
          );
        },
      ),
    );
  }

  Widget _vaccinationCard(Vaccination vaccination) {
    final now = DateTime.now();
    final diff = vaccination.nextDueDate.difference(now).inDays;

    Color statusColor;
    String statusText;

    if (diff < 0) {
      statusColor = Colors.red;
      statusText = 'Overdue';
    } else if (diff <= 7) {
      statusColor = Colors.orange;
      statusText = 'Due Soon';
    } else {
      statusColor = Colors.green;
      statusText = 'Upcoming';
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: Icon(Icons.vaccines, color: statusColor),
        title: Text(
          vaccination.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Next Due: ${vaccination.nextDueDate.toLocal().toString().split(' ')[0]}',
            ),
            Text(
              statusText,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
