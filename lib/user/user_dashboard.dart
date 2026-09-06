import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../common/new_request_screen.dart';
import 'user_request_details_screen.dart';
import '../login_screen.dart';
import '../models/request_model.dart';
import '../models/user_model.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(currentUser?.uid).snapshots(),
      builder: (context, userSnapshot) {
        UserModel? userData;
        if (userSnapshot.hasData && userSnapshot.data!.exists) {
          userData = UserModel.fromMap(userSnapshot.data!.data() as Map<String, dynamic>, userSnapshot.data!.id);
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Blue Header
                _buildHeader(context, userData),

                // Summary Stats
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('requests').where('requesterId', isEqualTo: currentUser?.uid).snapshots(),
                    builder: (context, snapshot) {
                      int total = snapshot.hasData ? snapshot.data!.docs.length : 0;
                      int open = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'Pending' || d['status'] == 'Assigned' || d['status'] == 'In Progress').length : 0;
                      int done = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'Completed').length : 0;
                      int rejected = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'Rejected').length : 0;

                      return Row(
                        children: [
                          _buildStatCard(total.toString(), 'Total'),
                          const SizedBox(width: 8),
                          _buildStatCard(open.toString(), 'Open'),
                          const SizedBox(width: 8),
                          _buildStatCard(done.toString(), 'Done'),
                          const SizedBox(width: 8),
                          _buildStatCard(rejected.toString(), 'Rejected'),
                        ],
                      );
                    }
                  ),
                ),

                // Submit New Request
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const NewRequestScreen()),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2463EB), Color(0xFF3B82F6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF2463EB).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Submit New Request',
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Report equipment issues quickly',
                                style: TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                            ],
                          ),
                          const Icon(Icons.add_circle, color: Colors.white, size: 40),
                        ],
                      ),
                    ),
                  ),
                ),

                // My Requests Section
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('My Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(onPressed: () {}, child: const Text('See all')),
                    ],
                  ),
                ),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('requests').where('requesterId', isEqualTo: currentUser?.uid).limit(3).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text("No requests found"));

                    return Column(
                      children: docs.map((doc) {
                        final req = RequestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
                        Color statusBg = const Color(0xFFF1F5F9);
                        Color statusColor = Colors.grey;
                        if (req.status == 'In Progress') { statusBg = const Color(0xFFFCE7F3); statusColor = const Color(0xFFDB2777); }
                        else if (req.status == 'Assigned') { statusBg = const Color(0xFFDBEAFE); statusColor = const Color(0xFF2563EB); }
                        else if (req.status == 'Completed') { statusBg = const Color(0xFFDCFCE7); statusColor = const Color(0xFF16A34A); }
                        else if (req.status == 'Pending') { statusBg = const Color(0xFFFEF9C3); statusColor = const Color(0xFFCA8A04); }

                        return _buildRequestCard(context, req);
                      }).toList(),
                    );
                  }
                ),

                // My Info Card
                if (userData != null) _buildMyInfoCard(userData),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildMyInfoCard(UserModel user) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('My Info', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildInfoRow('Department', user.department ?? 'General'),
          const Divider(height: 24),
          _buildInfoRow('Employee ID', user.employeeId ?? 'Not Assigned'),
          const Divider(height: 24),
          _buildInfoRow('Email', user.email),
        ],
      ),
    );
  }

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  Widget _buildHeader(BuildContext context, UserModel? user) {
    String name = user?.name ?? "User";
    String subtitle = "${user?.department ?? 'Production'} Dept. · ${user?.employeeId ?? ''}";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_getGreeting(), style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTapDown: (TapDownDetails details) {
              showMenu(
                context: context,
                position: RelativeRect.fromLTRB(details.globalPosition.dx, details.globalPosition.dy, details.globalPosition.dx, details.globalPosition.dy),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                items: [
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red, size: 20),
                        SizedBox(width: 12),
                        Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ).then((value) async {
                if (value == 'logout') {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
                  }
                }
              });
            },
            child: CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF3B82F6),
              child: Text(name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String val, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, RequestModel req) {
    Color statusBg = const Color(0xFFF1F5F9);
    Color statusColor = Colors.grey;
    if (req.status == 'In Progress') { statusBg = const Color(0xFFFCE7F3); statusColor = const Color(0xFFDB2777); }
    else if (req.status == 'Assigned') { statusBg = const Color(0xFFDBEAFE); statusColor = const Color(0xFF2563EB); }
    else if (req.status == 'Completed') { statusBg = const Color(0xFFDCFCE7); statusColor = const Color(0xFF16A34A); }
    else if (req.status == 'Pending') { statusBg = const Color(0xFFFEF9C3); statusColor = const Color(0xFFCA8A04); }

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => UserRequestDetailsScreen(requestId: req.id)));
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(req.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), overflow: TextOverflow.ellipsis)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(12)),
                  child: Text(req.status, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${req.id} · ${req.createdAt.day}/${req.createdAt.month}', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
            if (req.technicianName != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 14, color: Colors.indigo),
                  const SizedBox(width: 8),
                  Text('Technician: ${req.technicianName}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 15)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ],
    );
  }
}
