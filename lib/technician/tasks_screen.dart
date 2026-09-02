import 'package:flutter/material.dart';
import 'tech_update_status_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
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
          'My Tasks',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('All', '5'),
                _buildFilterChip('Assigned', '3'),
                _buildFilterChip('In Progress', '1'),
                _buildFilterChip('Completed', '1'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tasks List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildTaskCard(
                  context,
                  'Compressor oil leakage',
                  'REQ-2041',
                  'Air Compressor #2',
                  'In Progress',
                  'Breakdown',
                  'High',
                  '05 Aug 2025',
                  'Plant A - Bay 3',
                  const Color(0xFFFCE7F3),
                  const Color(0xFFDB2777),
                  Colors.red,
                ),
                _buildTaskCard(
                  context,
                  'Pump bearing noise',
                  'REQ-2035',
                  'Water Pump Station',
                  'Assigned',
                  'Corrective',
                  'Medium',
                  '06 Aug 2025',
                  'Plant A - Basement',
                  const Color(0xFFDBEAFE),
                  const Color(0xFF2563EB),
                  Colors.orange,
                ),
                _buildTaskCard(
                  context,
                  'Valve inspection & test',
                  'REQ-2033',
                  'Steam Valve #3',
                  'Assigned',
                  'Preventive',
                  'Low',
                  '08 Aug 2025',
                  'Utility Block',
                  const Color(0xFFDBEAFE),
                  const Color(0xFF2563EB),
                  Colors.blue,
                ),
                _buildTaskCard(
                  context,
                  'Gear coupling alignment',
                  'REQ-2032',
                  'Cooling Tower Fan',
                  'Assigned',
                  'Preventive',
                  'Medium',
                  '09 Aug 2025',
                  'Plant B - Roof',
                  const Color(0xFFDBEAFE),
                  const Color(0xFF2563EB),
                  Colors.orange,
                ),
                const SizedBox(height: 20),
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

  Widget _buildTaskCard(
    BuildContext context,
    String title,
    String id,
    String machine,
    String status,
    String type,
    String priority,
    String date,
    String location,
    Color statusBg,
    Color statusColor,
    Color typeDotColor,
  ) {
    return Container(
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
                  title,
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
                  status,
                  style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(id, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          Row(
            children: [
              const Icon(Icons.settings_outlined, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(machine, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Type & Priority
              Row(
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: typeDotColor, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(type, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
                  const SizedBox(width: 12),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    priority,
                    style: TextStyle(
                      color: priority == 'High' ? Colors.red : (priority == 'Medium' ? Colors.orange : Colors.green),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Update Button
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TechUpdateStatusScreen(requestId: id),
                      ),
                    );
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
              Text('Due $date', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              const SizedBox(width: 12),
              const Icon(Icons.location_on_outlined, size: 16, color: Colors.pink),
              const SizedBox(width: 4),
              Text(location, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}
