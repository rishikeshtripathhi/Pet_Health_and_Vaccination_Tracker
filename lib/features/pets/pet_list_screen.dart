import 'package:flutter/material.dart';
import 'pet_service.dart';
import 'pet_model.dart';
import 'add_pet_screen.dart';
import 'edit_pet_screen.dart';
import '../vaccinations/vaccination_list_screen.dart';

class PetListScreen extends StatelessWidget {
  const PetListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Pets")),

      body: StreamBuilder<List<Pet>>(
        stream: PetService().getPets(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pets = snapshot.data!;

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pets.length + 1,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              if (index == pets.length) {
                return _addPetCard(context);
              }

              final pet = pets[index];

              return Dismissible(
                key: ValueKey(pet.id),
                direction: DismissDirection.endToStart,

                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),

                onDismissed: (_) async {
                  await PetService().deletePet(pet.id);

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text("Pet Deleted")));
                },

                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VaccinationListScreen(petId: pet.id),
                      ),
                    );
                  },

                  onLongPress: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditPetScreen(petId: pet.id),
                      ),
                    );
                  },

                  child: _petCard(context, pet),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _petCard(BuildContext context, Pet pet) {
    Color bg = _petColor(pet.type);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 6),
            color: Colors.black.withOpacity(.08),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 18),

          CircleAvatar(
            radius: 42,
            backgroundColor: Colors.white,
            child: Icon(_petIcon(pet.type), size: 40, color: Colors.teal),
          ),

          const Spacer(),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(26),
              ),
            ),
            child: Column(
              children: [
                Text(
                  pet.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 6),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(pet.type, style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addPetCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddPetScreen()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 40, color: Colors.grey),
            SizedBox(height: 8),
            Text("Add Pet"),
          ],
        ),
      ),
    );
  }

  IconData _petIcon(String type) {
    switch (type.toLowerCase()) {
      case "dog":
        return Icons.pets;
      case "cat":
        return Icons.pets;
      case "bird":
        return Icons.flutter_dash;
      default:
        return Icons.pets;
    }
  }

  Color _petColor(String type) {
    switch (type.toLowerCase()) {
      case "dog":
        return Colors.orange.shade100;
      case "cat":
        return Colors.blue.shade100;
      case "bird":
        return Colors.green.shade100;
      default:
        return Colors.purple.shade100;
    }
  }
}
