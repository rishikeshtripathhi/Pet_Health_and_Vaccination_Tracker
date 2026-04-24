import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../auth/login_screen.dart';
import '../pets/pet_list_screen.dart';
import '../vaccinations/vaccination_list_screen.dart';
import '../vaccinations/vaccination_filter.dart';
import 'dashboard_service.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        /// 🔴 IF LOGGED OUT → SHOW LOGIN
        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        final user = snapshot.data!;
        final userId = user.uid;

        final displayName =
            user.displayName ?? (user.email?.split('@').first ?? "Pet Owner");

        return Scaffold(
          backgroundColor: const Color(0xffF4F7FB),

          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.teal,
            title: const Text("Pet Health Dashboard"),
          ),

          /// ⭐ FAB SAME AS YOUR UI
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xffC9B6E4),
            icon: const Icon(Icons.pets, color: Colors.deepPurple),
            label: const Text(
              "Add Pet",
              style: TextStyle(color: Colors.deepPurple),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PetListScreen()),
              );
            },
          ),

          drawer: _buildDrawer(context, user),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// ⭐ WELCOME BANNER
                _welcomeBanner(displayName),

                const SizedBox(height: 18),

                /// ⭐ BIG QUICK BUTTONS (LIKE SCREENSHOT)
                Row(
                  children: [
                    Expanded(
                      child: _bigQuickButton(
                        title: "My Pets",
                        icon: Icons.pets,
                        color: Colors.teal.shade200,
                        textColor: Colors.teal.shade800,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PetListScreen(),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _bigQuickButton(
                        title: "Vaccinations",
                        icon: Icons.vaccines,
                        color: Colors.deepPurple.shade100,
                        textColor: Colors.deepPurple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const VaccinationListScreen(petId: null),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                const Text(
                  "Overview",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _dashboardCard(
                        context: context,
                        stream: DashboardService().petCount(userId),
                        title: "Pets",
                        icon: Icons.pets,
                        color: Colors.teal,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PetListScreen(),
                            ),
                          );
                        },
                      ),
                    ),

                    Expanded(
                      child: _dashboardCard(
                        context: context,
                        stream: DashboardService().upcomingVaccinationsCount(
                          userId,
                        ),
                        title: "Upcoming",
                        icon: Icons.calendar_today,
                        color: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const VaccinationListScreen(
                                petId: null,
                                filter: VaccinationFilter.upcoming,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    Expanded(
                      child: _dashboardCard(
                        context: context,
                        stream: DashboardService().overdueVaccinationsCount(
                          userId,
                        ),
                        title: "Overdue",
                        icon: Icons.warning,
                        color: Colors.red,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const VaccinationListScreen(
                                petId: null,
                                filter: VaccinationFilter.overdue,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// ⭐ BIG BUTTON STYLE
  Widget _bigQuickButton({
    required String title,
    required IconData icon,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: textColor),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ⭐ DRAWER
  Widget _buildDrawer(BuildContext context, User user) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.teal),
            accountName: Text(user.displayName ?? user.email ?? ""),
            accountEmail: Text(user.email ?? ""),
            currentAccountPicture: const CircleAvatar(
              child: Icon(Icons.person),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.pets),
            title: const Text("My Pets"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PetListScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
    );
  }

  /// ⭐ BANNER
  Widget _welcomeBanner(String name) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff00B4DB), Color(0xff0083B0)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(Icons.pets, size: 42, color: Colors.white),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Welcome Back",
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ⭐ OVERVIEW CARD
  Widget _dashboardCard({
    required BuildContext context,
    required Stream<int> stream,
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        final value = snapshot.data ?? 0;

        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(height: 8),
                Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(title),
              ],
            ),
          ),
        );
      },
    );
  }
}
