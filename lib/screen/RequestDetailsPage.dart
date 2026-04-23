

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class RequestDetailsPage extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final bool isEditable;

  const RequestDetailsPage({
    super.key,
    required this.docId,
    required this.data,
    required this.isEditable,
  });

  /// 📞 CALL FUNCTION
  Future<void> makePhoneCall(String phone) async {
    final Uri url = Uri(scheme: 'tel', path: phone);

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      debugPrint("Could not launch $url");
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Urgent":
        return Colors.red;
      case "Closed":
        return Colors.green;
      case "Cancel":
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  Future<void> updateStatus(String status) async {
    await FirebaseFirestore.instance
        .collection('requests')
        .doc(docId)
        .update({'status': status});
  }

  Future<void> deleteRequest(BuildContext context) async {
    await FirebaseFirestore.instance
        .collection('requests')
        .doc(docId)
        .delete();

    Navigator.pop(context);
  }

  Widget detailTile(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Colors.red.shade50,
        child: Icon(icon, color: Colors.red),
      ),
      title: Text(title, style: const TextStyle(fontSize: 12)),
      subtitle: Text(
        value,
        style: const TextStyle(
            fontWeight: FontWeight.bold, fontSize: 15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = getStatusColor(data['status'] ?? '');
    final phone = data['phone'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      body: Column(
        children: [

          /// 🌈 HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// 🔙 BACK
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),

                const SizedBox(height: 20),

                /// 🧑 NAME
                Text(
                  data['name'] ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                /// 🩸 BLOOD
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    data['bloodGroup'] ?? '',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// 📄 BODY
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [

                  /// DETAILS CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        )
                      ],
                    ),
                    child: Column(
                      children: [

                        detailTile(Icons.local_hospital, "Hospital",
                            data['hospital'] ?? ''),

                        detailTile(Icons.location_on, "Location",
                            data['location'] ?? ''),

                        /// 📞 CLICKABLE PHONE
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.red.shade50,
                            child: const Icon(Icons.phone, color: Colors.red),
                          ),
                          title: const Text("Phone",
                              style: TextStyle(fontSize: 12)),
                          subtitle: Text(
                            phone,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.call,
                                color: Colors.green),
                            onPressed: () => makePhoneCall(phone),
                          ),
                          onTap: () => makePhoneCall(phone),
                        ),

                        detailTile(Icons.science, "Units",
                            "${data['units'] ?? 0}"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// STATUS
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      data['status'] ?? '',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// 🔘 EDIT BUTTONS (ONLY OWNER)
                  if (isEditable) ...[

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => updateStatus("Closed"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text("Close"),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => updateStatus("Cancel"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text("Cancel"),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// DELETE
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => deleteRequest(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Delete Request"),
                      ),
                    ),
                  ]
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}