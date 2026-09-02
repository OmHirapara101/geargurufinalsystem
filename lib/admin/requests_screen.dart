import 'package:flutter/material.dart';
import 'request_details_screen.dart';
import 'update_status_screen.dart';
import '../common/new_request_screen.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String selectedFilter = 'All';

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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('All', '6'),
                _buildFilterChip('Pending', '1'),
                _buildFilterChip('In Progress', '1'),
                _buildFilterChip('Completed', '2'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Request List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildRequestCard(
                  context,
                  'Compressor oil leakage',
                  'REQ-2041 · Air Compressor #2',
                  'In Progress',
                  'Breakdown',
                  'High',
                  'VV',
                  '04 Aug',
                  const Color(0xFFFCE7F3),
                  const Color(0xFFDB2777),
                  Colors.red,
                ),
                _buildRequestCard(
                  context,
                  'CNC preventive maintenance',
                  'REQ-2040 · CNC Mill #1',
                  'Assigned',
                  'Preventive',
                  'Medium',
                  'MK',
                  '04 Aug',
                  const Color(0xFFDBEAFE),
                  const Color(0xFF2563EB),
                  Colors.blue,
                ),
                _buildRequestCard(
                  context,
                  'Hydraulic pressure drop issue',
                  'REQ-2039 · Hydraulic Press',
                  'Completed',
                  'Corrective',
                  'High',
                  'KD',
                  '03 Aug',
                  const Color(0xFFDCFCE7),
                  const Color(0xFF16A34A),
                  Colors.orange,
                ),
                _buildRequestCard(
                  context,
                  'Belt alignment check required',
                  'REQ-2038 · Conveyor Belt A',
                  'Pending',
                  'Preventive',
                  'Low',
                  null,
                  '03 Aug',
                  const Color(0xFFFEF9C3),
                  const Color(0xFFCA8A04),
                  Colors.blue,
                ),
                _buildRequestCard(
                  context,
                  'Generator startup failure',
                  'REQ-2037 · Generator #3',
                  'Rejected',
                  'Breakdown',
                  'High',
                  'DC',
                  '02 Aug',
                  const Color(0xFFFEE2E2),
                  const Color(0xFFDC2626),
                  Colors.red,
                ),
                _buildRequestCard(
                  context,
                  'HVAC filter replacement',
                  'REQ-2036 · HVAC Unit #2',
                  'Completed',
                  'Preventive',
                  'Low',
                  'RD',
                  '01 Aug',
                  const Color(0xFFDCFCE7),
                  const Color(0xFF16A34A),
                  Colors.blue,
                ),
                const SizedBox(height: 16),
              ],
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
        String id = subtitle.split(' · ')[0];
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
                Text(
                  type,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(width: 16),
                // Priority
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: priority == 'High' ? Colors.red : (priority == 'Medium' ? Colors.orange : Colors.green),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  priority,
                  style: TextStyle(
                    color: priority == 'High' ? Colors.red : (priority == 'Medium' ? Colors.orange : Colors.green),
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
