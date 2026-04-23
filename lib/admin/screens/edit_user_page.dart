
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditUserPage extends StatefulWidget {
  final DocumentSnapshot user;

  const EditUserPage({super.key, required this.user});

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {

  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final ageController = TextEditingController();
  final addressController = TextEditingController();
  final placeController = TextEditingController();
  final whatsappController = TextEditingController();
  final lastDonationController = TextEditingController();

  String? selectedBloodGroup;
  String availabilityStatus = "available";
  bool abroadStatus = false;

  @override
  void initState() {
    super.initState();

    final u = widget.user;

    nameController.text = u['name'] ?? '';
    usernameController.text = u['username'] ?? '';
    emailController.text = u['email'] ?? '';
    mobileController.text = u['mobile'] ?? '';
    ageController.text = u['age']?.toString() ?? '';
    addressController.text = u['address'] ?? '';
    placeController.text = u['place'] ?? '';
    whatsappController.text = u['whatsapp_number'] ?? '';
    lastDonationController.text = u['last_donation_date'] ?? '';

    selectedBloodGroup = u['bloodGroup'];
    availabilityStatus = u['availability_status'];
    abroadStatus = u['abroad_status'];
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      lastDonationController.text =
          "${picked.year}-${picked.month}-${picked.day}";
    }
  }

  Future<void> updateUser() async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.id)
          .update({
        'name': nameController.text,
        'username': usernameController.text,
        'email': emailController.text,
        'mobile': mobileController.text,
        'bloodGroup': selectedBloodGroup,
        'address': addressController.text,
        'place': placeController.text,
        'age': int.tryParse(ageController.text) ?? 0,
        'whatsapp_number': whatsappController.text,
        'last_donation_date': lastDonationController.text,
        'availability_status': availabilityStatus,
        'abroad_status': abroadStatus,
        'updated_at': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User Updated ✅")),
      );

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Widget _textField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _dropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: DropdownButtonFormField<String>(
        value: selectedBloodGroup,
        decoration: InputDecoration(
          labelText: "Blood Group",
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        items: ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"]
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (val) => setState(() => selectedBloodGroup = val),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String name = nameController.text;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      body: Column(
        children: [

          /// 🔝 HEADER (SafeArea TOP ONLY)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4A6CF7), Color(0xFF6A8DFF)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    const Text(
                      "Edit User",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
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
                  16,
                  16,
                  16,
                  MediaQuery.of(context).viewPadding.bottom + 16,
                ),
                child: Column(
                  children: [

                    /// 👤 PROFILE
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.blue.shade100,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : "?",
                        style: const TextStyle(
                          fontSize: 28,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// 📄 FORM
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

                          _textField("Name", nameController),
                          _textField("Username", usernameController),
                          _textField("Email", emailController),
                          _textField("Mobile", mobileController),

                          _dropdown(),

                          _textField("Age", ageController),
                          _textField("Address", addressController),
                          _textField("Place", placeController),
                          _textField("WhatsApp", whatsappController),

                          GestureDetector(
                            onTap: pickDate,
                            child: AbsorbPointer(
                              child: _textField("Last Donation", lastDonationController),
                            ),
                          ),

                          DropdownButtonFormField<String>(
                            value: availabilityStatus,
                            decoration: const InputDecoration(labelText: "Availability"),
                            items: ["available", "not_available"]
                                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                                .toList(),
                            onChanged: (val) =>
                                setState(() => availabilityStatus = val!),
                          ),

                          SwitchListTile(
                            title: const Text("Abroad"),
                            value: abroadStatus,
                            onChanged: (val) =>
                                setState(() => abroadStatus = val),
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: updateUser,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: const Text("Update"),
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}