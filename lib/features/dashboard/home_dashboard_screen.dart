import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../pets/pet_list_screen.dart';
import '../pets/add_pet_screen.dart';
import 'dashboard_service.dart';

class HomeDashboardScreen extends StatelessWidget {
  final String userId;

  const HomeDashboardScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Pet Health Tracker')),

      // ☰ Drawer
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.teal),
              accountName: Text(user?.displayName ?? 'Pet Owner'),
              accountEmail: Text(user?.email ?? ''),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.teal, size: 36),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👋 Welcome Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(Icons.pets, size: 40, color: Colors.teal),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome back,',
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          user?.displayName ?? 'Pet Owner',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 📊 Summary Section
            const Text(
              'Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                StreamBuilder<int>(
                  stream: DashboardService().petCount(userId),
                  builder: (context, snapshot) {
                    return _SummaryCard(
                      title: 'Pets',
                      value: snapshot.data?.toString() ?? '0',
                      icon: Icons.pets,
                      color: Colors.teal,
                    );
                  },
                ),
                StreamBuilder<int>(
                  stream: DashboardService().upcomingVaccinationsCount(userId),
                  builder: (context, snapshot) {
                    return _SummaryCard(
                      title: 'Upcoming',
                      value: snapshot.data?.toString() ?? '0',
                      icon: Icons.event,
                      color: Colors.orange,
                    );
                  },
                ),
                StreamBuilder<int>(
                  stream: DashboardService().overdueVaccinationsCount(userId),
                  builder: (context, snapshot) {
                    return _SummaryCard(
                      title: 'Overdue',
                      value: snapshot.data?.toString() ?? '0',
                      icon: Icons.warning,
                      color: Colors.red,
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 32),

            // ⚡ Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Pet'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddPetScreen()),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.list),
                label: const Text('View My Pets'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PetListScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🔹 Summary Card Widget
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(title, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
