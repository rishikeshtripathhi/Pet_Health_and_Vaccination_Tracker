import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../vaccinations/vaccination_list_screen.dart';
import 'edit_pet_screen.dart';
import 'pet_service.dart';

class PetDetailScreen extends StatelessWidget {
  final String petId;
  final String petName;

  const PetDetailScreen({
    super.key,
    required this.petId,
    required this.petName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(petName),
        actions: [
          // ✏️ EDIT PET
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Pet',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EditPetScreen(petId: petId)),
              );
            },
          ),

          // 🗑 DELETE PET
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete Pet',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🐾 PET OVERVIEW CARD
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: const [
                    Icon(Icons.pets, size: 40, color: Colors.teal),
                    SizedBox(width: 16),
                    Text(
                      'Pet Health Overview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 💉 VACCINATIONS CARD
            _infoCard(
              title: 'Vaccinations',
              subtitle: 'View & manage vaccination schedule',
              icon: Icons.vaccines,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VaccinationListScreen(petId: petId),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 REUSABLE INFO CARD
  Widget _infoCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: Colors.teal),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  // ⚠️ DELETE CONFIRMATION DIALOG
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Pet'),
        content: const Text(
          'This will permanently delete the pet and all associated vaccinations.\n\nAre you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await PetService().deletePet(petId);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Back to pet list
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
