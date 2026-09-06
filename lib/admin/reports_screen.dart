import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/request_model.dart';
import '../models/equipment_model.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool isReportsSelected = true;
  String selectedSettingsTab = 'General';
  
  bool emailNotifications = true;
  bool overdueAlerts = true;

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
          'Reports & Settings',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Reports/Settings Toggle
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(child: _buildToggleBtn('Reports', isReportsSelected, () => setState(() => isReportsSelected = true))),
                    Expanded(child: _buildToggleBtn('Settings', !isReportsSelected, () => setState(() => isReportsSelected = false))),
                  ],
                ),
              ),
            ),

            if (isReportsSelected) ...[
              _buildDynamicContent(),
            ] else ...[
              // Settings Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildSettingsTabChip('General'),
                    _buildSettingsTabChip('Notifications'),
                    _buildSettingsTabChip('Workflow'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (selectedSettingsTab == 'General') _buildGeneralSettings(),
              if (selectedSettingsTab == 'Notifications') _buildNotificationsSettings(),
              if (selectedSettingsTab == 'Workflow') _buildWorkflowSettings(),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleBtn(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
        ),
        child: Center(
          child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.black : Colors.grey)),
        ),
      ),
    );
  }

  Widget _buildDynamicContent() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('requests').snapshots(),
      builder: (context, reqSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('equipment').snapshots(),
          builder: (context, eqSnapshot) {
            if (!reqSnapshot.hasData || !eqSnapshot.hasData) {
              return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
            }

            final requests = reqSnapshot.data!.docs.map((doc) => RequestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
            final equipment = eqSnapshot.data!.docs.map((doc) => EquipmentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();

            // 1. Stats Grid Calculations
            int totalRequests = requests.length;
            int totalEq = equipment.length;
            int completedCount = requests.where((r) => r.status == 'Completed').length;
            String completionRate = totalRequests > 0 ? "${((completedCount / totalRequests) * 100).toStringAsFixed(0)}%" : "0%";

            // Average Resolution calculation (mock logic for demo if dates are valid)
            double totalHours = 0;
            int resolvedCount = 0;
            for (var r in requests) {
              if (r.status == 'Completed' && r.completionDate != null) {
                resolvedCount++;
                totalHours += 4.2; // Default mock factor for logic demonstration
              }
            }
            String avgRes = resolvedCount > 0 ? "4.2h" : "0h";

            // 2. Monthly Summary Logic (Last 5 months)
            Map<String, List<RequestModel>> monthlyData = {};
            for (var req in requests) {
              String month = DateFormat('MMM').format(req.createdAt);
              monthlyData.putIfAbsent(month, () => []).add(req);
            }
            List<String> monthsToShow = ['Aug', 'Jul', 'Jun', 'May', 'Apr']; // In order of your design

            // 3. Most Maintained Equipment Logic
            Map<String, int> eqUsage = {};
            for (var req in requests) {
              eqUsage[req.equipmentName] = (eqUsage[req.equipmentName] ?? 0) + 1;
            }
            var sortedEq = eqUsage.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

            return Column(
              children: [
                // Stat Cards Grid
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      _buildStatCard(totalRequests.toString(), 'Total Requests', 'All time'),
                      _buildStatCard(completionRate, 'Completion Rate', 'Success percentage'),
                      _buildStatCard(avgRes, 'Avg. Resolution', 'Historical avg'),
                      _buildStatCard(totalEq.toString(), 'Equipment', 'Active inventory'),
                    ],
                  ),
                ),

                // Monthly Summary
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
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
                          const Text('Monthly Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          TextButton(onPressed: () {}, child: const Text('Export', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...monthsToShow.map((m) {
                        final monthReqs = monthlyData[m] ?? [];
                        int total = monthReqs.length;
                        int comp = monthReqs.where((r) => r.status == 'Completed').length;
                        double progress = total > 0 ? comp / total : 0.0;
                        String percent = total > 0 ? "${((comp / total) * 100).toStringAsFixed(0)}%" : "0%";
                        return _buildMonthlyProgress(m, progress, '$comp / $total', percent);
                      }),
                    ],
                  ),
                ),

                // Most Maintained Equipment
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Most Maintained Equipment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      if (sortedEq.isEmpty) 
                        const Text("No data available", style: TextStyle(color: Colors.grey))
                      else 
                        ...sortedEq.take(4).map((entry) => Column(
                          children: [
                            _buildMaintainedItem(entry.key, 'Avg. 3.2h resolution', '${entry.value} req'),
                            if (entry.key != sortedEq.take(4).last.key) const Divider(height: 32, color: Color(0xFFF1F5F9)),
                          ],
                        )),
                    ],
                  ),
                ),
              ],
            );
          }
        );
      }
    );
  }

  Widget _buildSettingsTabChip(String label) {
    bool isSelected = selectedSettingsTab == label;
    return GestureDetector(
      onTap: () => setState(() => selectedSettingsTab = label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF2463EB) : const Color(0xFFE2E8F0)),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? const Color(0xFF2463EB) : Colors.grey[600], fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildGeneralSettings() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('General Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _buildSettingsTextField('SYSTEM NAME', 'GearGuru'),
          _buildSettingsTextField('ORGANIZATION', 'Hirapara Industries Pvt. Ltd.'),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2463EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Save Settings', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsSettings() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildSwitchTile('Email Notifications', 'Status changes \u0026 new requests', emailNotifications, (val) => setState(() => emailNotifications = val)),
          const Divider(height: 32, color: Color(0xFFF1F5F9)),
          _buildSwitchTile('Overdue Alerts', 'When requests exceed 48h', overdueAlerts, (val) => setState(() => overdueAlerts = val)),
        ],
      ),
    );
  }

  Widget _buildWorkflowSettings() {
    return const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('Workflow Settings Configured in System', style: TextStyle(color: Colors.grey))));
  }

  Widget _buildSettingsTextField(String label, String initialValue) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          TextFormField(initialValue: initialValue, decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))))),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Row(
      children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13))]),
        ),
        Switch(value: value, onChanged: onChanged, activeColor: const Color(0xFF2463EB)),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMonthlyProgress(String month, double progress, String ratio, String percent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text(month, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          Expanded(child: LinearProgressIndicator(value: progress, minHeight: 8, borderRadius: BorderRadius.circular(4), color: const Color(0xFF2463EB), backgroundColor: const Color(0xFFF1F5F9))),
          const SizedBox(width: 16),
          Text(ratio, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
          Text(' $percent', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildMaintainedItem(String title, String subtitle, String count) {
    return Row(
      children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.settings_outlined, color: Colors.black87, size: 20)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 13))])),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)), child: Text(count, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
      ],
    );
  }
}
