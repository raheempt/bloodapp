
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class CreateUserPage extends StatefulWidget {
//   const CreateUserPage({super.key});

//   @override
//   State<CreateUserPage> createState() => _CreateUserPageState();
// }

// class _CreateUserPageState extends State<CreateUserPage> {

//   final nameController = TextEditingController();
//   final usernameController = TextEditingController();
//   final emailController = TextEditingController();
//   final mobileController = TextEditingController();
//   final ageController = TextEditingController();
//   final addressController = TextEditingController();
//   final placeController = TextEditingController();
//   final whatsappController = TextEditingController();
//   final lastDonationController = TextEditingController();

//   String? selectedBloodGroup;
//   String availabilityStatus = "available";
//   bool abroadStatus = false;

//   bool userExists = false;
//   bool isChecking = false;

//   Future<void> pickDate() async {
//     DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime.now(),
//     );

//     if (pickedDate != null) {
//       lastDonationController.text =
//           "${pickedDate.year}-${pickedDate.month}-${pickedDate.day}";
//     }
//   }

//   Future<void> checkUserExists(String mobile) async {
//     if (mobile.isEmpty) return;

//     setState(() => isChecking = true);

//     final doc = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(mobile)
//         .get();

//     setState(() {
//       userExists = doc.exists;
//       isChecking = false;
//     });
//   }

//   Future<void> saveUser() async {
//     try {
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(mobileController.text)
//           .set({
//         'name': nameController.text,
//         'username': usernameController.text,
//         'email': emailController.text,
//         'mobile': mobileController.text,
//         'bloodGroup': selectedBloodGroup,
//         'address': addressController.text,
//         'place': placeController.text,
//         'age': int.tryParse(ageController.text) ?? 0,
//         'whatsapp_number': whatsappController.text,
//         'last_donation_date': lastDonationController.text,
//         'availability_status': availabilityStatus,
//         'abroad_status': abroadStatus,
//         'created_at': FieldValue.serverTimestamp(),
//         'updated_at': FieldValue.serverTimestamp(),
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("User saved successfully ✅")),
//       );

//       clearFields();

//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }
//   }

//   void clearFields() {
//     nameController.clear();
//     usernameController.clear();
//     emailController.clear();
//     mobileController.clear();
//     ageController.clear();
//     addressController.clear();
//     placeController.clear();
//     whatsappController.clear();
//     lastDonationController.clear();

//     setState(() {
//       selectedBloodGroup = null;
//       availabilityStatus = "available";
//       abroadStatus = false;
//       userExists = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F6FB),

//       body: SafeArea(
//         child: Column(
//           children: [



//             /// 📄 BODY
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.fromLTRB(
//                   10,
//                   10,
//                   10,
//                   MediaQuery.of(context).padding.bottom + 20,
//                 ),
//                 child: Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.08),
//                         blurRadius: 20,
//                         offset: const Offset(0, 10),
//                       )
//                     ],
//                   ),
//                   child: Column(
//                     children: [

//                       _textField("Full Name", Icons.person, nameController),
//                       _textField("Username", Icons.account_circle, usernameController),
//                       _textField("Email", Icons.email, emailController),

//                       _textField(
//                         "Mobile",
//                         Icons.phone,
//                         mobileController,
//                         onChanged: (value) {
//                           if (value.length >= 4) {
//                             checkUserExists(value);
//                           }
//                         },
//                       ),

//                       _dropdown(),
//                       _textField("Age", Icons.cake, ageController),
//                       _textField("Address", Icons.home, addressController),
//                       _textField("Place", Icons.location_on, placeController),
//                       _textField("WhatsApp Number", Icons.message, whatsappController),

//                       /// DATE
//                       Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 10),
//                         child: TextField(
//                           controller: lastDonationController,
//                           readOnly: true,
//                           onTap: pickDate,
//                           decoration: InputDecoration(
//                             hintText: "Last Donation Date",
//                             prefixIcon: const Icon(Icons.date_range),
//                             filled: true,
//                             fillColor: const Color(0xFFF1F3F9),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide.none,
//                             ),
//                           ),
//                         ),
//                       ),

//                       _availabilityDropdown(),

//                       SwitchListTile(
//                         title: const Text("Abroad Status"),
//                         value: abroadStatus,
//                         onChanged: (value) {
//                           setState(() => abroadStatus = value);
//                         },
//                       ),

//                       const SizedBox(height: 20),

//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           OutlinedButton(
//                             onPressed: () => Navigator.pop(context),
//                             child: const Text("Cancel"),
//                           ),
//                           const SizedBox(width: 10),
//                           ElevatedButton(
//                             onPressed: () {
//                               if (userExists) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                       content: Text("User already exists ❌")),
//                                 );
//                                 return;
//                               }

//                               if (nameController.text.isNotEmpty &&
//                                   mobileController.text.isNotEmpty &&
//                                   selectedBloodGroup != null) {
//                                 saveUser();
//                               } else {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                       content: Text("Fill required fields")),
//                                 );
//                               }
//                             },
//                             child: const Text("Save"),
//                           ),
//                         ],
//                       )
//                     ],
//                   ),
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _textField(
//     String hint,
//     IconData icon,
//     TextEditingController controller, {
//     Function(String)? onChanged,
//   }) {
//     bool isMobileField = hint == "Mobile";

//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: TextField(
//         controller: controller,
//         onChanged: onChanged,
//         keyboardType:
//             hint == "Age" ? TextInputType.number : TextInputType.text,
//         decoration: InputDecoration(
//           hintText: hint,
//           prefixIcon: Icon(icon),
//           filled: true,
//           fillColor: const Color(0xFFF1F3F9),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           errorText:
//               isMobileField && userExists ? "User already exists ❌" : null,
//           suffixIcon: isMobileField && isChecking
//               ? const Padding(
//                   padding: EdgeInsets.all(10),
//                   child: SizedBox(
//                     height: 16,
//                     width: 16,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   ),
//                 )
//               : null,
//         ),
//       ),
//     );
//   }

//   Widget _dropdown() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: DropdownButtonFormField<String>(
//         value: selectedBloodGroup,
//         decoration: InputDecoration(
//           hintText: "Blood Group",
//           prefixIcon: const Icon(Icons.bloodtype),
//           filled: true,
//           fillColor: const Color(0xFFF1F3F9),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//         ),
//         items: ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"]
//             .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//             .toList(),
//         onChanged: (val) => setState(() => selectedBloodGroup = val),
//       ),
//     );
//   }

//   Widget _availabilityDropdown() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: DropdownButtonFormField<String>(
//         value: availabilityStatus,
//         decoration: InputDecoration(
//           hintText: "Availability",
//           prefixIcon: const Icon(Icons.check_circle),
//           filled: true,
//           fillColor: const Color(0xFFF1F3F9),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//         ),
//         items: ["available", "not_available"]
//             .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//             .toList(),
//         onChanged: (val) => setState(() => availabilityStatus = val!),
//       ),
//     );
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CreateUserPage extends StatefulWidget {
  const CreateUserPage({super.key});

  @override
  State<CreateUserPage> createState() => _CreateUserPageState();
}

class _CreateUserPageState extends State<CreateUserPage> {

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
  String availabilityStatus = "Available";
  bool abroadStatus = false;

  bool userExists = false;
  bool isChecking = false;

  Future<void> pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      lastDonationController.text =
          "${pickedDate.year}-${pickedDate.month}-${pickedDate.day}";
    }
  }

  Future<void> checkUserExists(String mobile) async {
    if (mobile.isEmpty) return;

    setState(() => isChecking = true);

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(mobile)
        .get();

    setState(() {
      userExists = doc.exists;
      isChecking = false;
    });
  }

  Future<void> saveUser() async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(mobileController.text)
          .set({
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
        'created_at': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User saved ✅")),
      );

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      appBar: AppBar(
        title: const Text("Create User"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),

      body: SafeArea(
        child: Column(
          children: [

            /// 📄 FORM
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    _field("Full Name", Icons.person, nameController),
                    _field("Username", Icons.account_circle, usernameController),
                    _field("Email", Icons.email, emailController),

                    _field(
                      "Mobile",
                      Icons.phone,
                      mobileController,
                      onChanged: (v) => checkUserExists(v),
                      isError: userExists,
                      isLoading: isChecking,
                    ),

                    _bloodDropdown(),

                    _field("Age", Icons.cake, ageController),

                    _field("Address", Icons.home, addressController),
                    _field("Place", Icons.location_on, placeController),

                    _field("WhatsApp", Icons.message, whatsappController),

                    /// DATE
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: TextField(
                        controller: lastDonationController,
                        readOnly: true,
                        onTap: pickDate,
                        decoration: InputDecoration(
                          labelText: "Last Donation Date",
                          prefixIcon: const Icon(Icons.date_range),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    _availabilityDropdown(),

                    SwitchListTile(
                      title: const Text("Abroad Status"),
                      value: abroadStatus,
                      onChanged: (v) => setState(() => abroadStatus = v),
                    ),
                  ],
                ),
              ),
            ),

            /// 🔻 BOTTOM BUTTONS (HALF-HALF)
            Row(
              children: [

                /// CANCEL
                Expanded(
                  child: SizedBox(
                    height: 60,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        shape: const RoundedRectangleBorder(),
                      ),
                      child: const Text("Cancel"),
                    ),
                  ),
                ),

                /// SAVE
                Expanded(
                  child: SizedBox(
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {
                        if (userExists) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("User exists ❌")),
                          );
                          return;
                        }

                        if (nameController.text.isNotEmpty &&
                            mobileController.text.isNotEmpty &&
                            selectedBloodGroup != null) {
                          saveUser();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Fill required fields")),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        shape: const RoundedRectangleBorder(),
                      ),
                      child: const Text("Save",style: TextStyle(color: Color.fromARGB(255, 245, 247, 248)),),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  /// 🔤 TEXT FIELD WITH FLOATING LABEL
  Widget _field(String label, IconData icon, TextEditingController controller,
      {Function(String)? onChanged,
      bool isError = false,
      bool isLoading = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label, // 👈 FLOATING LABEL
          prefixIcon: Icon(icon),
          errorText: isError ? "Already exists" : null,
          suffixIcon: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _bloodDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: DropdownButtonFormField<String>(
        value: selectedBloodGroup,
        decoration: InputDecoration(
          labelText: "Blood Group",
          prefixIcon: const Icon(Icons.bloodtype),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        items: ["A+","A-","B+","B-","O+","O-","AB+","AB-"]
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) => setState(() => selectedBloodGroup = v),
      ),
    );
  }

  Widget _availabilityDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: DropdownButtonFormField<String>(
        value: availabilityStatus,
        decoration: InputDecoration(
          labelText: "Availability",
          prefixIcon: const Icon(Icons.check_circle),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        items: ["Available", "Not_Available"]
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) => setState(() => availabilityStatus = v!),
      ),
    );
  }
}