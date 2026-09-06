import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'user_request_details_screen.dart';
import '../common/new_request_screen.dart';
import '../models/request_model.dart';

class UserRequestsScreen extends StatefulWidget {
  const UserRequestsScreen({super.key});

  @override
  State<UserRequestsScreen> createState() => _UserRequestsScreenState();
}

class _UserRequestsScreenState extends State<UserRequestsScreen> {
  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
          onPressed: () {},
        ),
        title: const Text(
          'My Requests',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NewRequestScreen()),
              );
            },
            child: const Text(
              '+ New',
              style: TextStyle(color: Color(0xFF2463EB), fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // Filters
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('requests').where('requesterId', isEqualTo: user?.uid).snapshots(),
            builder: (context, snapshot) {
              int all = snapshot.hasData ? snapshot.data!.docs.length : 0;
              int pending = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'Pending').length : 0;
              int inProgress = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'In Progress').length : 0;
              int completed = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'Completed').length : 0;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildFilterChip('All', all.toString()),
                    _buildFilterChip('Pending', pending.toString()),
                    _buildFilterChip('In Progress', inProgress.toString()),
                    _buildFilterChip('Completed', completed.toString()),
                  ],
                ),
              );
            }
          ),

          const SizedBox(height: 16),

          // Request List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('requests').where('requesterId', isEqualTo: user?.uid).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final docs = snapshot.data!.docs;
                final filteredDocs = docs.where((doc) {
                  if (selectedFilter == 'All') return true;
                  return doc['status'] == selectedFilter;
                }).toList();

                if (filteredDocs.isEmpty) return const Center(child: Text("No requests found"));

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final req = RequestModel.fromMap(filteredDocs[index].data() as Map<String, dynamic>, filteredDocs[index].id);
                    
                    Color statusBg = const Color(0xFFF1F5F9);
                    Color statusColor = Colors.grey;
                    if (req.status == 'In Progress') { statusBg = const Color(0xFFFCE7F3); statusColor = const Color(0xFFDB2777); }
                    else if (req.status == 'Assigned') { statusBg = const Color(0xFFDBEAFE); statusColor = const Color(0xFF2563EB); }
                    else if (req.status == 'Completed') { statusBg = const Color(0xFFDCFCE7); statusColor = const Color(0xFF16A34A); }
                    else if (req.status == 'Pending') { statusBg = const Color(0xFFFEF9C3); statusColor = const Color(0xFFCA8A04); }
                    else if (req.status == 'Rejected') { statusBg = const Color(0xFFFEE2E2); statusColor = const Color(0xFFDC2626); }

                    return _buildRequestCard(context, req, statusBg, statusColor);
                  },
                );
              }
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String count) {
    bool isSelected = selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF2463EB) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF2463EB) : Colors.grey[600],
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFDBEAFE) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF2463EB) : Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(
    BuildContext context,
    RequestModel req,
    Color statusBg,
    Color statusColor,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UserRequestDetailsScreen(requestId: req.id)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    req.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    req.status,
                    style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${req.id} · ${req.equipmentName}', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 14, color: Colors.indigo),
                const SizedBox(width: 8),
                Text('Technician: ${req.technicianName ?? "Not yet assigned"}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
