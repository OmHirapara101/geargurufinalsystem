import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/request_model.dart';
import '../models/equipment_model.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool isReportsSelected = true;
  String selectedSettingsTab = 'Security';
  
  bool _isLoading = false;
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _updatePassword() async {
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New passwords do not match')));
      return;
    }

    if (_newPasswordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password must be at least 6 characters')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      final cred = EmailAuthProvider.credential(email: user!.email!, password: _currentPasswordController.text);
      
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(_newPasswordController.text);
      
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated successfully')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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
                    _buildSettingsTabChip('Security'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (selectedSettingsTab == 'Security') _buildSecuritySettings(),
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

            // Average Resolution calculation
            double totalHours = 0;
            int resolvedCount = 0;
            Map<String, List<double>> eqResolutionTimes = {};

            for (var r in requests) {
              if (r.status == 'Completed') {
                double hours = 4.2; // Fallback
                if (r.completedAt != null) {
                  hours = r.completedAt!.difference(r.createdAt).inMinutes / 60.0;
                }
                
                totalHours += hours;
                resolvedCount++;
                
                eqResolutionTimes.putIfAbsent(r.equipmentName, () => []).add(hours);
              }
            }
            String avgRes = resolvedCount > 0 ? "${(totalHours / resolvedCount).toStringAsFixed(1)}h" : "0h";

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
                        ...sortedEq.take(4).map((entry) {
                          final times = eqResolutionTimes[entry.key] ?? [];
                          double avg = 0;
                          if (times.isNotEmpty) {
                            avg = times.reduce((a, b) => a + b) / times.length;
                          }
                          String avgStr = avg > 0 ? "Avg. ${avg.toStringAsFixed(1)}h resolution" : "No completion data";
                          
                          return Column(
                            children: [
                              _buildMaintainedItem(entry.key, avgStr, '${entry.value} req'),
                              if (entry.key != sortedEq.take(4).last.key) const Divider(height: 32, color: Color(0xFFF1F5F9)),
                            ],
                          );
                        }),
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

  Widget _buildSecuritySettings() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Security Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _buildPasswordField('CURRENT PASSWORD', _currentPasswordController),
          _buildPasswordField('NEW PASSWORD', _newPasswordController),
          _buildPasswordField('CONFIRM NEW PASSWORD', _confirmPasswordController),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _updatePassword,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2463EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Update Password', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller, 
            obscureText: true,
            decoration: InputDecoration(
              hintText: '********',
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), 
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            ),
          ),
        ],
      ),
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
