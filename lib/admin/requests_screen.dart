import 'package:flutter/material.dart';
import 'request_details_screen.dart';
import 'update_status_screen.dart';
import '../common/new_request_screen.dart';
import '../services/database_service.dart';
import '../models/request_model.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  final DatabaseService _db = DatabaseService();
  String selectedFilter = 'All';
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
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
          'Requests',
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
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => setState(() => searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search requests...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
          ),

          // Filters
          StreamBuilder<List<RequestModel>>(
            stream: _db.getRequests(),
            builder: (context, snapshot) {
              int all = snapshot.hasData ? snapshot.data!.length : 0;
              int pending = snapshot.hasData ? snapshot.data!.where((r) => r.status == 'Pending').length : 0;
              int inProgress = snapshot.hasData ? snapshot.data!.where((r) => r.status == 'In Progress').length : 0;
              int completed = snapshot.hasData ? snapshot.data!.where((r) => r.status == 'Completed').length : 0;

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
            child: StreamBuilder<List<RequestModel>>(
              stream: _db.getRequests(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final allRequests = snapshot.data!;
                final filteredRequests = allRequests.where((req) {
                  bool matchesFilter = selectedFilter == 'All' || req.status == selectedFilter;
                  bool matchesSearch = req.title.toLowerCase().contains(searchQuery) || 
                                     req.id.toLowerCase().contains(searchQuery) ||
                                     req.equipmentName.toLowerCase().contains(searchQuery);
                  return matchesFilter && matchesSearch;
                }).toList();

                if (filteredRequests.isEmpty) {
                  return const Center(child: Text("No requests found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredRequests.length,
                  itemBuilder: (context, index) {
                    final req = filteredRequests[index];
                    
                    Color statusBg = const Color(0xFFF1F5F9);
                    Color statusColor = Colors.grey;
                    if (req.status == 'In Progress') { statusBg = const Color(0xFFFCE7F3); statusColor = const Color(0xFFDB2777); }
                    else if (req.status == 'Assigned') { statusBg = const Color(0xFFDBEAFE); statusColor = const Color(0xFF2563EB); }
                    else if (req.status == 'Completed') { statusBg = const Color(0xFFDCFCE7); statusColor = const Color(0xFF16A34A); }
                    else if (req.status == 'Pending') { statusBg = const Color(0xFFFEF9C3); statusColor = const Color(0xFFCA8A04); }
                    else if (req.status == 'Rejected') { statusBg = const Color(0xFFFEE2E2); statusColor = const Color(0xFFDC2626); }

                    Color typeDotColor = Colors.blue;
                    if (req.type == 'Breakdown') typeDotColor = Colors.red;
                    if (req.type == 'Corrective') typeDotColor = Colors.orange;

                    String dateStr = "${req.createdAt.day} ${_getMonth(req.createdAt.month)}";

                    return _buildRequestCard(
                      context,
                      req.id,
                      req.title,
                      '${req.id} · ${req.equipmentName}',
                      req.status,
                      req.type,
                      req.priority,
                      req.technicianName != null ? req.technicianName!.split(' ').map((e) => e[0]).join() : null,
                      dateStr,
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

  String _getMonth(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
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
    String id,
    String title,
    String subtitle,
    String status,
    String type,
    String priority,
    String? techInitials,
    String date,
    Color statusBg,
    Color statusColor,
    Color typeDotColor,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RequestDetailsScreen(requestId: id)),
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
                    title,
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        status,
                        style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Type
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: typeDotColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    type,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 16),
                // Priority
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: priority == 'High' ? Colors.red : (priority == 'Medium' ? Colors.orange : (priority == 'Urgent' ? Colors.red[800] : Colors.green)),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  priority,
                  style: TextStyle(
                    color: priority == 'High' ? Colors.red : (priority == 'Medium' ? Colors.orange : (priority == 'Urgent' ? Colors.red[800] : Colors.green)),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                // Technician and Date
                if (techInitials != null) ...[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: Color(0xFFEFF6FF), shape: BoxShape.circle),
                    child: Text(
                      techInitials,
                      style: const TextStyle(color: Color(0xFF2563EB), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ] else ...[
                  const Icon(Icons.remove, size: 16, color: Colors.grey),
                ],
                const SizedBox(width: 8),
                Text(
                  date,
                  style: TextStyle(color: Colors.grey[400], fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
