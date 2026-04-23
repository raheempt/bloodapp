import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RequestFormPage extends StatefulWidget {
  final String userId;        // ✅ ADD THIS
  final String bloodGroup;    // ✅ ADD THIS

      // final String requestData ;
          // final String docId;

  const RequestFormPage({
    super.key,
    required this.userId,     // ✅ FIX
    required this.bloodGroup, // ✅ FIX
    // required this.requestData,
    // required this.docId
  });

  @override
  State<RequestFormPage> createState() => _RequestFormPageState();
}

class _RequestFormPageState extends State<RequestFormPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController hospitalController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController unitController = TextEditingController();

  String? bloodGroup = "A+";
  String status = "Urgent";
  String? userId;

  /// 🔥 SAVE TO FIREBASE
  Future<void> submitRequest() async {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        unitController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('requests').add({
      'userId': widget.userId,
      'name': nameController.text,
      'bloodGroup': bloodGroup,
      'hospital': hospitalController.text,
      'location': locationController.text,
      'phone': phoneController.text,
      'units': int.parse(unitController.text),
      'status': status,
      'createdAt': Timestamp.now(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Request Submitted")),
    );
Navigator.pop(context);
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //   ),
    // );
  }

  @override
  Widget build(BuildContext context) {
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Blood Request",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "Fill details for quick response",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          /// 📄 FORM
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  /// 🧊 CARD
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),

                    child: Column(
                      children: [
                        buildInput("Patient Name", Icons.person, nameController),

                        const SizedBox(height: 16),

                        /// 🩸 BLOOD GROUP
                        dropdownField(
                          label: "Blood Group",
                          value: bloodGroup!,
                          items: ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"],
                          onChanged: (val) {
                            setState(() => bloodGroup = val);
                          },
                        ),

                        const SizedBox(height: 16),

                        buildInput("Hospital", Icons.local_hospital, hospitalController),

                        const SizedBox(height: 16),

                        buildInput("Location", Icons.location_on, locationController),

                        const SizedBox(height: 16),

                        buildInput(
                          "Contact No",
                          Icons.phone,
                          phoneController,
                          keyboard: TextInputType.phone,
                        ),

                        const SizedBox(height: 16),

                        /// 🩸 UNITS
                        buildInput(
                          "Units Required",
                          Icons.bloodtype,
                          unitController,
                          keyboard: TextInputType.number,
                        ),

                        const SizedBox(height: 16),

                        /// 🔄 STATUS
                        dropdownField(
                          label: "Request Status",
                          value: status,
                          items: ["Urgent", "Cancel", "Closed"],
                          onChanged: (val) {
                            setState(() => status = val!);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// 🔴 BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 5,
                      ),
                      onPressed: submitRequest,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            "Submit Request",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  /// ✨ INPUT FIELD
  Widget buildInput(String label, IconData icon,
      TextEditingController controller,
      {TextInputType keyboard = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboard,
            decoration: InputDecoration(
              icon: Icon(icon, color: Colors.red),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  /// 🔽 DROPDOWN FIELD
  Widget dropdownField({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            items: items.map((e) {
              return DropdownMenuItem(
                value: e,
                child: Text(e),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
// ..........................................................