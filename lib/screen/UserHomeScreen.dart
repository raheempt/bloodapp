// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:bloodapp/screen/Profile screen.dart';
// import 'package:bloodapp/screen/RequestFormPage.dart';
// import 'package:bloodapp/screen/RequestDetailsPage.dart';

// class UserHomeScreen extends StatefulWidget {
//   final String userId;

//   const UserHomeScreen({super.key, required this.userId});

//   @override
//   State<UserHomeScreen> createState() => _UserHomeScreenState();
// }

// class _UserHomeScreenState extends State<UserHomeScreen>
//     with SingleTickerProviderStateMixin {
//   String? userBloodGroup;
//   late TabController _tabController;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//     _fetchUserBloodGroup();
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchUserBloodGroup() async {
//     try {
//       final doc = await FirebaseFirestore.instance
//           .collection('users')
//           .doc(widget.userId)
//           .get();

//       if (!doc.exists || doc.data() == null) return;

//       final data = doc.data()!;
//       final blood = (data['bloodGroup'] ?? data['blood_group'] ?? '')
//           .toString()
//           .trim()
//           .toUpperCase();

//       if (mounted) setState(() => userBloodGroup = blood);
//     } catch (e) {
//       debugPrint('Error fetching blood group: $e');
//     }
//   }

//   Color _statusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'urgent':
//         return Colors.red;
//       case 'closed':
//         return Colors.green;
//       case 'cancel':
//         return Colors.grey;
//       default:
//         return Colors.orange;
//     }
//   }

//   Widget _requestCard({
//     required String docId,
//     required Map<String, dynamic> data,
//     required bool isOwner,
//     required bool isEditable,
//   }) {
//     final blood    = data['bloodGroup']?.toString() ?? '';
//     final hospital = data['hospital']?.toString()   ?? '';
//     final location = data['location']?.toString()   ?? '';
//     final units    = data['units']?.toString()       ?? '0';
//     final status   = data['status']?.toString()      ?? '';

//     return InkWell(
//       borderRadius: BorderRadius.circular(16),
//       onTap: () => Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => RequestDetailsPage(
//             docId: docId,
//             data: data,
//             isEditable: isEditable,
//           ),
//         ),
//       ),
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: isOwner ? Colors.blue.shade50 : Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: isOwner ? Colors.blue.shade200 : Colors.grey.shade200,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 6,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             CircleAvatar(
//               radius: 28,
//               backgroundColor: Colors.red.shade100,
//               child: Text(
//                 blood,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   color: Colors.red,
//                   fontSize: 13,
//                 ),
//               ),
//             ),

//             const SizedBox(width: 12),

//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (isOwner && !isEditable)
//                     Container(
//                       margin: const EdgeInsets.only(bottom: 6),
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 8, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: Colors.blue,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: const Text(
//                         'My Request',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 10,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),

//                   Text(
//                     hospital,
//                     style: const TextStyle(
//                         fontWeight: FontWeight.bold, fontSize: 15),
//                   ),

//                   const SizedBox(height: 2),

//                   Text(
//                     location,
//                     style: const TextStyle(color: Colors.grey, fontSize: 13),
//                   ),

//                   const SizedBox(height: 6),

//                   Wrap(
//                     spacing: 8,
//                     runSpacing: 4,
//                     crossAxisAlignment: WrapCrossAlignment.center,
//                     children: [
//                       Text(
//                         'Units: $units',
//                         style: const TextStyle(fontSize: 13),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 8, vertical: 2),
//                         decoration: BoxDecoration(
//                           color: _statusColor(status).withOpacity(0.15),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           status.isEmpty ? 'Pending' : status,
//                           style: TextStyle(
//                             color: _statusColor(status),
//                             fontWeight: FontWeight.bold,
//                             fontSize: 12,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),

//             if (isEditable)
//               const Padding(
//                 padding: EdgeInsets.only(left: 8, top: 4),
//                 child: Icon(Icons.edit, color: Colors.blue, size: 20),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAllRequests() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('requests')
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (snapshot.hasError) {
//           return Center(
//             child: Padding(
//               padding: const EdgeInsets.all(24),
//               child: Text(
//                 'Error: ${snapshot.error}',
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: Colors.red),
//               ),
//             ),
//           );
//         }
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final docs = snapshot.data!.docs.where((doc) {
//           final d = doc.data() as Map<String, dynamic>;
//           final blood =
//               (d['bloodGroup'] ?? '').toString().trim().toUpperCase();
//           return blood == userBloodGroup;
//         }).toList();

//         if (docs.isEmpty) {
//           return const Center(
//             child: Text(
//               'No requests for your blood group yet.',
//               style: TextStyle(color: Colors.grey),
//             ),
//           );
//         }

//         docs.sort((a, b) {
//           final aData = a.data() as Map<String, dynamic>;
//           final bData = b.data() as Map<String, dynamic>;
//           final aOwn = aData['userId']?.toString() == widget.userId ? 0 : 1;
//           final bOwn = bData['userId']?.toString() == widget.userId ? 0 : 1;
//           if (aOwn != bOwn) return aOwn.compareTo(bOwn);
//           final aTime = aData['createdAt'] is Timestamp
//               ? (aData['createdAt'] as Timestamp).millisecondsSinceEpoch
//               : 0;
//           final bTime = bData['createdAt'] is Timestamp
//               ? (bData['createdAt'] as Timestamp).millisecondsSinceEpoch
//               : 0;
//           return bTime.compareTo(aTime);
//         });

//         return ListView.builder(
//           padding: const EdgeInsets.all(16),
//           itemCount: docs.length,
//           itemBuilder: (context, i) {
//             final doc  = docs[i];
//             final data = doc.data() as Map<String, dynamic>;
//             final isOwner = data['userId']?.toString() == widget.userId;
//             return _requestCard(
//               docId: doc.id,
//               data: data,
//               isOwner: isOwner,
//               isEditable: false,
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildMyRequests() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('requests')
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (snapshot.hasError) {
//           return Center(
//             child: Padding(
//               padding: const EdgeInsets.all(24),
//               child: Text(
//                 'Error: ${snapshot.error}',
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: Colors.red),
//               ),
//             ),
//           );
//         }
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final docs = snapshot.data!.docs.where((doc) {
//           final d = doc.data() as Map<String, dynamic>;
//           return d['userId']?.toString() == widget.userId;
//         }).toList();

//         if (docs.isEmpty) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.bloodtype_outlined,
//                     size: 64, color: Colors.grey.shade300),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'You have no requests yet.',
//                   style: TextStyle(color: Colors.grey),
//                 ),
//                 const SizedBox(height: 6),
//                 const Text(
//                   'Tap + to create one',
//                   style: TextStyle(color: Colors.grey, fontSize: 12),
//                 ),
//               ],
//             ),
//           );
//         }

//         docs.sort((a, b) {
//           final aData = a.data() as Map<String, dynamic>;
//           final bData = b.data() as Map<String, dynamic>;
//           final aTime = aData['createdAt'] is Timestamp
//               ? (aData['createdAt'] as Timestamp).millisecondsSinceEpoch
//               : 0;
//           final bTime = bData['createdAt'] is Timestamp
//               ? (bData['createdAt'] as Timestamp).millisecondsSinceEpoch
//               : 0;
//           return bTime.compareTo(aTime);
//         });

//         return ListView.builder(
//           padding: const EdgeInsets.all(16),
//           itemCount: docs.length,
//           itemBuilder: (context, i) {
//             final doc  = docs[i];
//             final data = doc.data() as Map<String, dynamic>;
//             return _requestCard(
//               docId: doc.id,
//               data: data,
//               isOwner: true,
//               isEditable: true,
//             );
//           },
//         );
//       },
//     );
//   }
//   @override
// Widget build(BuildContext context) {
//   if (userBloodGroup == null) {
//     return 
//      Scaffold(
//       body: SafeArea(
//         child: Center(child: CircularProgressIndicator()),
//       ),
//     );
//   }

//   return Scaffold(
//     backgroundColor: const Color(0xFFF4F6FB),

//     floatingActionButton: FloatingActionButton(
//       backgroundColor: Colors.red,
//       tooltip: 'New Request',
//       child: const Icon(Icons.add),
//       onPressed: () => Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => RequestFormPage(
//             userId: widget.userId,
//             bloodGroup: userBloodGroup!,
//           ),
//         ),
//       ),
//     ),

//     body: SafeArea(
//       child: Column(
//         children: [

//           /// 🔝 HEADER
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Color(0xFF4A6CF7), Color(0xFF6A8DFF)],
//               ),
//             ),
//             child: Column(
//               children: [

//                 /// TOP ROW
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'Welcome',
//                           style: TextStyle(
//                               color: Colors.white70, fontSize: 13),
//                         ),
//                         Text(
//                           'Blood Group: $userBloodGroup',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                             fontSize: 18,
//                           ),
//                         ),
//                       ],
//                     ),
//                     GestureDetector(
//                       onTap: () => Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) =>
//                               UserDetailsPage(userId: widget.userId),
//                         ),
//                       ),
//                       child: const CircleAvatar(
//                         backgroundColor: Colors.white24,
//                         child: Icon(Icons.person, color: Colors.white),
//                       ),
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 16),

//                 /// TABS
//                 TabBar(
//                   controller: _tabController,
//                   indicatorColor: Colors.white,
//                   indicatorWeight: 3,
//                   labelColor: Colors.white,
//                   unselectedLabelColor: Colors.white60,
//                   labelStyle: const TextStyle(fontWeight: FontWeight.bold),
//                   tabs: const [
//                     Tab(text: 'Requests'),
//                     Tab(text: 'My Requests'),
//                   ],
//                 ),
//               ],
//             ),
//           ),

//           /// 📄 BODY
//           Expanded(
//             child: TabBarView(
//               controller: _tabController,
//               children: [
//                 _buildAllRequests(),
//                 _buildMyRequests(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
// }
// // // ..............................................


// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:bloodapp/screen/Profile screen.dart';
// import 'package:bloodapp/screen/RequestFormPage.dart';
// import 'package:bloodapp/screen/RequestDetailsPage.dart';

// class UserHomeScreen extends StatefulWidget {
//   final String userId;

//   const UserHomeScreen({super.key, required this.userId});

//   @override
//   State<UserHomeScreen> createState() => _UserHomeScreenState();
// }

// class _UserHomeScreenState extends State<UserHomeScreen>
//     with SingleTickerProviderStateMixin {

//   String? userBloodGroup;
//   late TabController _tabController;

//   String searchQuery = "";

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//     _fetchUserBloodGroup();
//   }

//   Future<void> _fetchUserBloodGroup() async {
//     final doc = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(widget.userId)
//         .get();

//     if (doc.exists && doc.data() != null) {
//       final data = doc.data()!;
//       final blood = (data['bloodGroup'] ?? '').toString().toUpperCase();
//       setState(() => userBloodGroup = blood);
//     }
//   }

//   Color _statusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'urgent':
//         return Colors.red;
//       case 'closed':
//         return Colors.green;
//       default:
//         return Colors.orange;
//     }
//   }

//   /// 🔴 REQUEST CARD (MODERN UI)
//   Widget _requestCard(Map<String, dynamic> data, String docId) {
//     final blood = data['bloodGroup'] ?? '';
//     final hospital = data['hospital'] ?? '';
//     final location = data['location'] ?? '';
//     final status = data['status'] ?? '';

//     return InkWell(
//       borderRadius: BorderRadius.circular(16),
//       onTap: () => Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => RequestDetailsPage(
//             docId: docId,
//             data: data,
//             isEditable: false,
//           ),
//         ),
//       ),
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 6,
//             )
//           ],
//         ),
//         child: Row(
//           children: [

//             /// BLOOD
//             CircleAvatar(
//               radius: 26,
//               backgroundColor: Colors.red.shade100,
//               child: Text(
//                 blood,
//                 style: const TextStyle(
//                     color: Colors.red, fontWeight: FontWeight.bold),
//               ),
//             ),

//             const SizedBox(width: 12),

//             /// DETAILS
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     hospital,
//                     style: const TextStyle(
//                         fontWeight: FontWeight.bold, fontSize: 15),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     location,
//                     style: const TextStyle(color: Colors.grey),
//                   ),
//                 ],
//               ),
//             ),

//             /// STATUS
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//               decoration: BoxDecoration(
//                 color: _statusColor(status).withOpacity(0.15),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 status.isEmpty ? "Pending" : status,
//                 style: TextStyle(
//                   color: _statusColor(status),
//                   fontWeight: FontWeight.bold,
//                   fontSize: 12,
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   /// 🔍 REQUESTS WITH SEARCH
//   Widget _buildAllRequests() {
//     return Column(
//       children: [

//         /// SEARCH BAR
//         Padding(
//           padding: const EdgeInsets.all(12),
//           child: TextField(
//             decoration: InputDecoration(
//               // hintText: "Search blood / hospital / location",
//               prefixIcon: const Icon(Icons.search),
//               filled: true,
//               fillColor: Colors.white,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//             ),
//             onChanged: (value) {
//               setState(() => searchQuery = value.toLowerCase());
//             },
//           ),
//         ),

//         /// LIST
//         Expanded(
//           child: StreamBuilder<QuerySnapshot>(
//             stream: FirebaseFirestore.instance
//                 .collection('requests')
//                 .snapshots(),
//             builder: (context, snapshot) {

//               if (!snapshot.hasData) {
//                 return const Center(child: CircularProgressIndicator());
//               }

//               final docs = snapshot.data!.docs.where((doc) {
//                 final d = doc.data() as Map<String, dynamic>;

//                 final blood = (d['bloodGroup'] ?? '').toLowerCase();
//                 final hospital = (d['hospital'] ?? '').toLowerCase();
//                 final location = (d['location'] ?? '').toLowerCase();

//                 return blood.contains(searchQuery) ||
//                     hospital.contains(searchQuery) ||
//                     location.contains(searchQuery);
//               }).toList();

//               if (docs.isEmpty) {
//                 return const Center(child: Text("No results found"));
//               }

//               return ListView.builder(
//                 padding: const EdgeInsets.all(16),
//                 itemCount: docs.length,
//                 itemBuilder: (_, i) {
//                   final doc = docs[i];
//                   final data = doc.data() as Map<String, dynamic>;
//                   return _requestCard(data, doc.id);
//                 },
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   /// 👤 MY REQUESTS
//   Widget _buildMyRequests() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('requests')
//           .snapshots(),
//       builder: (context, snapshot) {

//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final docs = snapshot.data!.docs.where((doc) {
//           final d = doc.data() as Map<String, dynamic>;
//           return d['userId'] == widget.userId;
//         }).toList();

//         if (docs.isEmpty) {
//           return const Center(child: Text("No requests yet"));
//         }

//         return ListView.builder(
//           padding: const EdgeInsets.all(16),
//           itemCount: docs.length,
//           itemBuilder: (_, i) {
//             final doc = docs[i];
//             final data = doc.data() as Map<String, dynamic>;
//             return _requestCard(data, doc.id);
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {

//     if (userBloodGroup == null) {
//       return const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }

//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F6FB),

//       floatingActionButton: FloatingActionButton(
//         backgroundColor: Colors.red,
//         child: const Icon(Icons.add),
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => RequestFormPage(
//                 userId: widget.userId, bloodGroup: '',
//               ),
//             ),
//           );
//         },
//       ),

//       body: SafeArea(
//         child: Column(
//           children: [

//             /// 🔝 BEAUTIFUL HEADER
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF4A6CF7), Color(0xFF6A8DFF)],
//                 ),
//               ),
//               child: Column(
//                 children: [

//                   /// TOP ROW
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [

//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text(
//                             "Welcome",
//                             style: TextStyle(
//                                 color: Colors.white70, fontSize: 13),
//                           ),
//                           Text(
//                             "Blood Group: $userBloodGroup",
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                               fontSize: 18,
//                             ),
//                           ),
//                         ],
//                       ),

//                       GestureDetector(
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) =>
//                                   UserDetailsPage(userId: widget.userId),
//                             ),
//                           );
//                         },
//                         child: const CircleAvatar(
//                           backgroundColor: Colors.white24,
//                           child: Icon(Icons.person, color: Colors.white),
//                         ),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 16),

//                   /// TABS
//                   TabBar(
//                     controller: _tabController,
//                     indicatorColor: Colors.white,
//                     labelColor: Colors.white,
//                     unselectedLabelColor: Colors.white60,
//                     tabs: const [
//                       Tab(text: "Requests"),
//                       Tab(text: "My Requests"),
//                     ],
//                   ),
//                 ],
//               ),
//             ),

//             /// BODY
//             Expanded(
//               child: TabBarView(
//                 controller: _tabController,
//                 children: [
//                   _buildAllRequests(),
//                   _buildMyRequests(),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bloodapp/screen/Profile screen.dart';
import 'package:bloodapp/screen/RequestFormPage.dart';
import 'package:bloodapp/screen/RequestDetailsPage.dart';

class UserHomeScreen extends StatefulWidget {
  final String userId;

  const UserHomeScreen({super.key, required this.userId});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen>
    with SingleTickerProviderStateMixin {

  String? userBloodGroup;
  late TabController _tabController;

  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchUserBloodGroup();
  }

  Future<void> _fetchUserBloodGroup() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .get();

    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      final blood = (data['bloodGroup'] ?? '').toString().toUpperCase();
      setState(() => userBloodGroup = blood);
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'urgent':
        return Colors.red;
      case 'closed':
        return Colors.green;
      case 'cancel':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  /// 🔴 REQUEST CARD
  Widget _requestCard(
      Map<String, dynamic> data, String docId, bool isEditable) {

    final blood = data['bloodGroup'] ?? '';
    final hospital = data['hospital'] ?? '';
    final location = data['location'] ?? '';
    final status = data['status'] ?? '';

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RequestDetailsPage(
            docId: docId,
            data: data,
            isEditable: isEditable, // ✅ IMPORTANT
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isEditable ? Colors.blue.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEditable ? Colors.blue.shade200 : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
            )
          ],
        ),
        child: Row(
          children: [

            /// BLOOD
            CircleAvatar(
              radius: 26,
              backgroundColor: Colors.red.shade100,
              child: Text(
                blood,
                style: const TextStyle(
                    color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(width: 12),

            /// DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isEditable)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "My Request",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  Text(
                    hospital,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    location,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            /// STATUS
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.isEmpty ? "Pending" : status,
                    style: TextStyle(
                      color: _statusColor(status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),

                if (isEditable)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(Icons.edit, color: Colors.blue, size: 18),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }

  /// 🔍 ALL REQUESTS + SEARCH
  Widget _buildAllRequests() {
    return Column(
      children: [

        /// SEARCH
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
              // hintText: "Search blood / hospital / location",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              setState(() => searchQuery = value.toLowerCase());
            },
          ),
        ),

        /// LIST
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('requests')
                .snapshots(),
            builder: (context, snapshot) {

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs.where((doc) {
                final d = doc.data() as Map<String, dynamic>;

                final blood = (d['bloodGroup'] ?? '').toLowerCase();
                final hospital = (d['hospital'] ?? '').toLowerCase();
                final location = (d['location'] ?? '').toLowerCase();

                return blood.contains(searchQuery) ||
                    hospital.contains(searchQuery) ||
                    location.contains(searchQuery);
              }).toList();

              if (docs.isEmpty) {
                return const Center(child: Text("No results found"));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final doc = docs[i];
                  final data = doc.data() as Map<String, dynamic>;

                  final isOwner = data['userId'] == widget.userId;

                  return _requestCard(data, doc.id, isOwner);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// 👤 MY REQUESTS
  Widget _buildMyRequests() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('requests')
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs.where((doc) {
          final d = doc.data() as Map<String, dynamic>;
          return d['userId'] == widget.userId;
        }).toList();

        if (docs.isEmpty) {
          return const Center(child: Text("No requests yet"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final doc = docs[i];
            final data = doc.data() as Map<String, dynamic>;

            return _requestCard(data, doc.id, true); // ✅ editable
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    if (userBloodGroup == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RequestFormPage(
                userId: widget.userId,
                bloodGroup: userBloodGroup!, // ✅ FIXED
              ),
            ),
          );
        },
      ),

      body: SafeArea(
        child: Column(
          children: [

            /// HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4A6CF7), Color(0xFF6A8DFF)],
                ),
              ),
              child: Column(
                children: [

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Welcome",
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                          Text(
                            "Blood Group: $userBloodGroup",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),

                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  UserDetailsPage(userId: widget.userId),
                            ),
                          );
                        },
                        child: const CircleAvatar(
                          backgroundColor: Colors.white24,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  TabBar(
                    controller: _tabController,
                    indicatorColor: Colors.white,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white60,
                    tabs: const [
                      Tab(text: "Requests"),
                      Tab(text: "My Requests"),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildAllRequests(),
                  _buildMyRequests(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}