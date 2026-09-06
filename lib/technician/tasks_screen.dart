import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'tech_update_status_screen.dart';
import 'tech_request_details_screen.dart';
import '../models/request_model.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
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
          'My Tasks',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // Filter Chips
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('requests').where('technicianId', isEqualTo: user?.uid).snapshots(),
            builder: (context, snapshot) {
              int all = snapshot.hasData ? snapshot.data!.docs.length : 0;
              int assigned = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'Assigned').length : 0;
              int inProgress = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'In Progress').length : 0;
              int completed = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] == 'Completed').length : 0;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildFilterChip('All', all.toString()),
                    _buildFilterChip('Assigned', assigned.toString()),
                    _buildFilterChip('In Progress', inProgress.toString()),
                    _buildFilterChip('Completed', completed.toString()),
                  ],
                ),
              );
            }
          ),
          const SizedBox(height: 16),

          // Tasks List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('requests').where('technicianId', isEqualTo: user?.uid).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final docs = snapshot.data!.docs;
                final filteredDocs = docs.where((doc) {
                  if (selectedFilter == 'All') return true;
                  return doc['status'] == selectedFilter;
                }).toList();

                if (filteredDocs.isEmpty) return const Center(child: Text("No tasks found"));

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

                    Color typeDotColor = Colors.blue;
                    if (req.type == 'Breakdown') typeDotColor = Colors.red;
                    if (req.type == 'Corrective') typeDotColor = Colors.orange;

                    return _buildTaskCard(
                      context,
                      req,
                      statusBg,
                      statusColor,
                      typeDotColor,
                    );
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

  Widget _buildTaskCard(
    BuildContext context,
    RequestModel req,
    Color statusBg,
    Color statusColor,
    Color typeDotColor,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => TechRequestDetailsScreen(requestId: req.id)));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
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
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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
            Text(req.id, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
            Row(
              children: [
                const Icon(Icons.settings_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(req.equipmentName, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Row(
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: typeDotColor, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text(req.type, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
                    const SizedBox(width: 12),
                    Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle)),
                    const SizedBox(width: 12),
                    Text(
                      req.priority,
                      style: TextStyle(
                        color: req.priority == 'High' ? Colors.red : (req.priority == 'Medium' ? Colors.orange : Colors.green),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => TechUpdateStatusScreen(requestId: req.id)));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: const Text('Update', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const Divider(height: 32, color: Color(0xFFF1F5F9)),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFF2563EB)),
                const SizedBox(width: 6),
                Text('Due Tomorrow', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                const SizedBox(width: 12),
                const Icon(Icons.location_on_outlined, size: 16, color: Colors.pink),
                const SizedBox(width: 4),
                const Text('Plant A - Bay 3', style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
