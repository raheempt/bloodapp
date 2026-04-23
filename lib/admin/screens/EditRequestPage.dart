

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditRequestPage extends StatefulWidget {
  final DocumentSnapshot request;

  const EditRequestPage({super.key, required this.request});

  @override
  State<EditRequestPage> createState() => _EditRequestPageState();
}

class _EditRequestPageState extends State<EditRequestPage> {

  final nameController = TextEditingController();
  final hospitalController = TextEditingController();
  final locationController = TextEditingController();
  final phoneController = TextEditingController();
  final unitController = TextEditingController();

  String? bloodGroup;
  String status = "Urgent";

  @override
  void initState() {
    super.initState();

    final r = widget.request;

    nameController.text = r['name'];
    hospitalController.text = r['hospital'];
    locationController.text = r['location'];
    phoneController.text = r['phone'];
    unitController.text = r['units'].toString();

    bloodGroup = r['bloodGroup'];
    status = r['status'];
  }

  Future<void> updateRequest() async {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        unitController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill required fields")),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('requests')
        .doc(widget.request.id)
        .update({
      'name': nameController.text,
      'hospital': hospitalController.text,
      'location': locationController.text,
      'phone': phoneController.text,
      'units': int.tryParse(unitController.text) ?? 0,
      'bloodGroup': bloodGroup,
      'status': status,
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Updated ✅")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      body: Column(
        children: [

          /// 🔝 HEADER (SafeArea TOP)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB71C1C), Color(0xFFE53935)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Edit Request",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// 📄 BODY (SafeArea bottom)
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  MediaQuery.of(context).viewPadding.bottom + 20,
                ),
                child: Column(
                  children: [

                    /// 🧊 FORM CARD
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 15,
                          )
                        ],
                      ),
                      child: Column(
                        children: [

                          buildInput("Name", Icons.person, nameController),
                          const SizedBox(height: 16),

                          buildInput("Hospital", Icons.local_hospital, hospitalController),
                          const SizedBox(height: 16),

                          buildInput("Location", Icons.location_on, locationController),
                          const SizedBox(height: 16),

                          buildInput(
                            "Phone",
                            Icons.phone,
                            phoneController,
                            keyboard: TextInputType.phone,
                          ),
                          const SizedBox(height: 16),

                          buildInput(
                            "Units",
                            Icons.opacity,
                            unitController,
                            keyboard: TextInputType.number,
                          ),
                          const SizedBox(height: 16),

                          /// 🩸 BLOOD GROUP
                          dropdownField(
                            "Blood Group",
                            bloodGroup ?? "A+",
                            ["A+","A-","B+","B-","O+","O-","AB+","AB-"],
                            (val) => setState(() => bloodGroup = val),
                          ),

                          const SizedBox(height: 16),

                          /// 🔄 STATUS
                          dropdownField(
                            "Status",
                            status,
                            ["Urgent","Cancel","Closed"],
                            (val) => setState(() => status = val!),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// 🔴 UPDATE BUTTON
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
                        onPressed: updateRequest,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.save, color: Colors.white),
                            SizedBox(width: 10),
                            Text(
                              "Update Request",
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
            ),
          ),
        ],
      ),
    );
  }

  /// ✨ INPUT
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

  /// 🔽 DROPDOWN
  Widget dropdownField(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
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