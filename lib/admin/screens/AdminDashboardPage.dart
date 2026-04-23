

import 'package:bloodapp/admin/screens/RequestListPage.dart';
import 'package:bloodapp/admin/screens/user_list_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  /// 🔢 COUNT STREAM
  Stream<int> getCount(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        SystemNavigator.pop(); // ✅ EXIT APP
        return false;
      },

      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6FB),

        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// 🔹 HEADER
                const Text(
                  "Dashboard",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Manage your app easily",
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 30),

                /// 🔹 CARDS GRID
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,

                    children: [

                      /// 👤 USERS CARD
                      _dashboardCard(
                        title: "Users",
                        icon: Icons.people,
                        color1: const Color(0xFF4A6CF7),
                        color2: const Color(0xFF6A8DFF),
                        stream: getCount('users'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const UserListPage()),
                          );
                        },
                      ),

                      /// 🩸 REQUESTS CARD
                      _dashboardCard(
                        title: "Requests",
                        icon: Icons.bloodtype,
                        color1: const Color(0xFFB71C1C),
                        color2: const Color(0xFFE53935),
                        stream: getCount('requests'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RequestListPage()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 💎 CARD WIDGET
  Widget _dashboardCard({
    required String title,
    required IconData icon,
    required Color color1,
    required Color color2,
    required Stream<int> stream,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color1, color2]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color1.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// 🔹 ICON
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),

              const Spacer(),

              /// 🔢 COUNT
              StreamBuilder<int>(
                stream: stream,
                builder: (context, snapshot) {
                  final count = snapshot.data ?? 0;

                  return Text(
                    count.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),

              const SizedBox(height: 5),

              /// 📄 TITLE
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}