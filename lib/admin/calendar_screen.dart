import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/request_model.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Calendar',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Selector
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavButton(Icons.chevron_left, () {
                    setState(() => selectedDate = DateTime(selectedDate.year, selectedDate.month - 1));
                  }),
                  Text(
                    DateFormat('MMMM yyyy').format(selectedDate),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  _buildNavButton(Icons.chevron_right, () {
                    setState(() => selectedDate = DateTime(selectedDate.year, selectedDate.month + 1));
                  }),
                ],
              ),
            ),

            // Calendar Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']
                        .map((day) => Expanded(
                              child: Center(
                                child: Text(
                                  day,
                                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  _buildCalendarGrid(),
                ],
              ),
            ),

            // Legend
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _buildLegendItem('Breakdown', Colors.red),
                  _buildLegendItem('Preventive', Colors.blue),
                  _buildLegendItem('Corrective', Colors.orange),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
              child: Text(
                'Events · ${DateFormat('yyyy-MM-dd').format(selectedDate)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            // Dynamic Events List
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('requests').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final events = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final date = (data['createdAt'] as Timestamp).toDate();
                  return date.year == selectedDate.year && date.month == selectedDate.month && date.day == selectedDate.day;
                }).toList();

                if (events.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text("No events scheduled for this day"));

                return Column(
                  children: events.map((doc) {
                    final req = RequestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
                    Color color = Colors.blue;
                    if (req.type == 'Breakdown') color = Colors.red;
                    if (req.type == 'Corrective') color = Colors.orange;

                    return _buildEventCard(req.title, req.technicianName ?? 'Unassigned', req.status, color);
                  }).toList(),
                );
              }
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.black),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildCalendarGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('requests').snapshots(),
      builder: (context, snapshot) {
        int daysInMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
        DateTime firstDay = DateTime(selectedDate.year, selectedDate.month, 1);
        int startWeekday = firstDay.weekday % 7;

        List<Widget> days = [];
        for (int i = 0; i < startWeekday; i++) {
          days.add(const Expanded(child: SizedBox()));
        }

        Map<int, List<Color>> indicatorsMap = {};
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final date = (data['createdAt'] as Timestamp).toDate();
            if (date.year == selectedDate.year && date.month == selectedDate.month) {
              Color color = Colors.blue;
              if (data['type'] == 'Breakdown') color = Colors.red;
              if (data['type'] == 'Corrective') color = Colors.orange;
              
              indicatorsMap.putIfAbsent(date.day, () => []).add(color);
            }
          }
        }

        for (int i = 1; i <= daysInMonth; i++) {
          bool isSelected = i == selectedDate.day;
          List<Color> indicators = indicatorsMap[i] ?? [];

          days.add(Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedDate = DateTime(selectedDate.year, selectedDate.month, i)),
              child: Column(
                children: [
                  Container(
                    height: 32,
                    width: 32,
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF2463EB) : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$i',
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: indicators.take(3).map((color) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      height: 3, width: 8,
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                    )).toList(),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ));
        }

        int remaining = (7 - (days.length % 7)) % 7;
        for (int i = 0; i < remaining; i++) {
          days.add(const Expanded(child: SizedBox()));
        }

        List<Widget> rows = [];
        for (int i = 0; i < days.length; i += 7) {
          rows.add(Row(children: days.sublist(i, i + 7)));
        }

        return Column(children: rows);
      }
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildEventCard(String title, String tech, String status, Color color) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(tech, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(color: Colors.grey[700], fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
