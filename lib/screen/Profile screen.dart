
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UserDetailsPage extends StatefulWidget {
  final String userId;

  const UserDetailsPage({super.key, required this.userId});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(widget.userId)
              .snapshots(),

          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("User not found"));
            }

            /// 🔥 SAFE MAP
            final data =
                snapshot.data!.data() as Map<String, dynamic>;

            /// 🔥 SAFE BLOOD GROUP (handles both keys)
            String bloodGroup =
                data['bloodGroup'] ??
                data['blood_group'] ??
                "N/A";

            return Column(
              children: [
                /// HEADER
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFB71C1C), Color(0xFFE53935)],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),

                  child: Column(
                    children: [
                      /// BACK
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back,
                                color: Colors.white),
                            onPressed: () =>
                                Navigator.pop(context),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// BLOOD GROUP
                      Container(
                        height: 100,
                        width: 100,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Center(
                          child: Text(
                            bloodGroup,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// NAME
                      Text(
                        data['name'] ?? "",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 4),

                      /// MOBILE
                      Text(
                        data['mobile'] ?? "",
                        style:
                            const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                /// BODY
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        /// STATUS
                        _card(
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Availability Status",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              DropdownButton<String>(
                                value: data['availability_status'] ??
                                    "available",
                                underline: const SizedBox(),
                                items: ["available", "not_available"]
                                    .map((status) =>
                                        DropdownMenuItem(
                                          value: status,
                                          child: Text(status),
                                        ))
                                    .toList(),
                                onChanged: (value) async {
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(widget.userId)
                                      .update({
                                    'availability_status': value
                                  });
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// CONTACT
                        _card(
                          child: Column(
                            children: [
                              infoRow(Icons.phone,
                                  data['mobile'] ?? ""),
                              infoRow(Icons.message,
                                  data['whatsapp_number'] ?? ""),
                              infoRow(Icons.email,
                                  data['email'] ?? ""),
                              infoRow(Icons.person,
                                  data['username'] ?? ""),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// ADDRESS
                        _card(
                          child: Column(
                            children: [
                              infoRow(Icons.home,
                                  data['address'] ?? ""),
                              infoRow(Icons.location_on,
                                  data['place'] ?? ""),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// AGE
                        _card(
                          child: Column(
                            children: [
                              infoRow(Icons.cake,
                                  "${data['age'] ?? 0} years"),
                              infoRow(Icons.date_range,
                                  data['last_donation_date'] ?? ""),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// ABROAD
                        _card(
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Abroad Status"),
                              Switch(
                                value:
                                    data['abroad_status'] ?? false,
                                onChanged: (value) async {
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(widget.userId)
                                      .update({
                                    'abroad_status': value
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: child,
    );
  }
}
// .....................................................