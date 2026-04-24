import 'package:flutter/material.dart';

import 'vaccination_model.dart';
import 'vaccination_service.dart';
import 'vaccination_filter.dart';
import 'add_vaccination_screen.dart';
import 'edit_vaccination_screen.dart';

class VaccinationListScreen extends StatelessWidget {
  final String? petId;
  final VaccinationFilter filter;

  const VaccinationListScreen({
    super.key,
    this.petId,
    this.filter = VaccinationFilter.all,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_getTitle())),

      // ⭐ Add vaccination only inside pet
      floatingActionButton: petId == null
          ? null
          : FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddVaccinationScreen(petId: petId!),
                  ),
                );
              },
            ),

      body: StreamBuilder<List<Vaccination>>(
        stream: _getStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var vaccinations = snapshot.data!;
          final now = DateTime.now();

          // ⭐ Filters
          if (filter == VaccinationFilter.upcoming) {
            vaccinations = vaccinations
                .where((v) => v.nextDueDate.isAfter(now))
                .toList();
          }

          if (filter == VaccinationFilter.overdue) {
            vaccinations = vaccinations
                .where((v) => v.nextDueDate.isBefore(now))
                .toList();
          }

          vaccinations.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));

          if (vaccinations.isEmpty) {
            return _emptyState(context);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vaccinations.length,
            itemBuilder: (context, index) {
              final v = vaccinations[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Dismissible(
                  key: ValueKey(v.id),
                  direction: petId == null
                      ? DismissDirection.none
                      : DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) async {
                    await VaccinationService().deleteVaccination(v.petId, v.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Vaccination deleted")),
                    );
                  },
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onLongPress: petId == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditVaccinationScreen(
                                  petId: v.petId,
                                  vaccination: v,
                                ),
                              ),
                            );
                          },
                    child: _vaccinationCard(context, v),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Stream<List<Vaccination>> _getStream() {
    if (petId == null) {
      return VaccinationService().getAllVaccinations();
    } else {
      return VaccinationService().getVaccinations(petId!);
    }
  }

  String _getTitle() {
    switch (filter) {
      case VaccinationFilter.upcoming:
        return 'Upcoming Vaccinations';
      case VaccinationFilter.overdue:
        return 'Overdue Vaccinations';
      default:
        return 'Vaccinations';
    }
  }

  Widget _vaccinationCard(BuildContext context, Vaccination vaccination) {
    final now = DateTime.now();
    final daysLeft = vaccination.nextDueDate.difference(now).inDays;

    Color statusColor;
    String statusText;

    if (daysLeft < 0) {
      statusColor = Colors.red;
      statusText = "OVERDUE";
    } else if (daysLeft <= 7) {
      statusColor = Colors.orange;
      statusText = "DUE SOON";
    } else {
      statusColor = Colors.green;
      statusText = "UPCOMING";
    }

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: statusColor.withOpacity(0.2),
              child: Icon(Icons.vaccines, color: statusColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vaccination.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(_formatDate(vaccination.nextDueDate)),
                ],
              ),
            ),
            _statusChip(statusText, statusColor),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.vaccines, size: 70, color: Colors.grey),
            const SizedBox(height: 14),
            const Text(
              'No vaccinations found',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 18),
            if (petId == null) ...[
              const Text(
                "Add vaccinations from My Pets screen",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Go Back"),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
