import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/request_model.dart';
import 'package:intl/intl.dart';

class TechCalendarScreen extends StatefulWidget {
  const TechCalendarScreen({super.key});

  @override
  State<TechCalendarScreen> createState() => _TechCalendarScreenState();
}

class _TechCalendarScreenState extends State<TechCalendarScreen> {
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
        title: const Text('My Calendar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavButton(Icons.chevron_left, () => setState(() => selectedDate = DateTime(selectedDate.year, selectedDate.month - 1))),
                  Text(DateFormat('MMMM yyyy').format(selectedDate), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  _buildNavButton(Icons.chevron_right, () => setState(() => selectedDate = DateTime(selectedDate.year, selectedDate.month + 1))),
                ],
              ),
            ),

            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']
                        .map((day) => Expanded(child: Center(child: Text(day, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))))).toList(),
                  ),
                  const SizedBox(height: 16),
                  _buildCalendarGrid(),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Wrap(
                spacing: 16, runSpacing: 8,
                children: [
                  _buildLegendItem('Breakdown', Colors.red),
                  _buildLegendItem('Preventive', Colors.blue),
                  _buildLegendItem('Corrective', Colors.orange),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
              child: Text('My Tasks · ${DateFormat('yyyy-MM-dd').format(selectedDate)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            _buildEventsList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
      child: IconButton(icon: Icon(icon, color: Colors.black), onPressed: onTap),
    );
  }

  Widget _buildCalendarGrid() {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('requests').where('technicianId', isEqualTo: uid).snapshots(),
      builder: (context, snapshot) {
        int daysInMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
        int startWeekday = DateTime(selectedDate.year, selectedDate.month, 1).weekday % 7;

        List<Widget> days = List.generate(startWeekday, (_) => const Expanded(child: SizedBox()));

        Map<int, List<Color>> indicators = {};
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            final date = (doc['createdAt'] as Timestamp).toDate();
            if (date.year == selectedDate.year && date.month == selectedDate.month) {
              Color c = Colors.blue;
              if (doc['type'] == 'Breakdown') c = Colors.red;
              if (doc['type'] == 'Corrective') c = Colors.orange;
              indicators.putIfAbsent(date.day, () => []).add(c);
            }
          }
        }

        for (int i = 1; i <= daysInMonth; i++) {
          bool isSelected = i == selectedDate.day;
          days.add(Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedDate = DateTime(selectedDate.year, selectedDate.month, i)),
              child: Column(
                children: [
                  Container(
                    height: 32, width: 32,
                    decoration: BoxDecoration(color: isSelected ? const Color(0xFF2463EB) : Colors.transparent, shape: BoxShape.circle),
                    child: Center(child: Text('$i', style: TextStyle(color: isSelected ? Colors.white : Colors.black87))),
                  ),
                  const SizedBox(height: 4),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: (indicators[i] ?? []).take(3).map((c) => Container(margin: const EdgeInsets.symmetric(horizontal: 1), height: 3, width: 8, color: c)).toList()),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ));
        }

        while (days.length % 7 != 0) days.add(const Expanded(child: SizedBox()));

        List<Widget> rows = [];
        for (int i = 0; i < days.length; i += 7) rows.add(Row(children: days.sublist(i, i + 7)));
        return Column(children: rows);
      }
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 8), Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))]);
  }

  Widget _buildEventsList() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('requests').where('technicianId', isEqualTo: uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs.where((doc) {
          final date = (doc['createdAt'] as Timestamp).toDate();
          return date.year == selectedDate.year && date.month == selectedDate.month && date.day == selectedDate.day;
        }).toList();

        if (docs.isEmpty) return const Center(child: Text("No tasks for this day"));

        return Column(
          children: docs.map((doc) {
            Color c = Colors.blue;
            if (doc['type'] == 'Breakdown') c = Colors.red;
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Container(width: 4, height: 40, color: c),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(doc['title'], style: const TextStyle(fontWeight: FontWeight.bold)), Text(doc['status'], style: const TextStyle(color: Colors.grey))])),
                ],
              ),
            );
          }).toList(),
        );
      }
    );
  }
}
