import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/request_model.dart';

class UserDetailsScreen extends StatelessWidget {
  final String uid;
  const UserDetailsScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, userSnap) {
        if (!userSnap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        if (!userSnap.data!.exists) return const Scaffold(body: Center(child: Text("User not found")));

        final userData = UserModel.fromMap(userSnap.data!.data() as Map<String, dynamic>, userSnap.data!.id);

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Member Details', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            centerTitle: true,
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('requests').where(
              userData.role == 'Technician' ? 'technicianId' : 'requesterId', 
              isEqualTo: uid
            ).snapshots(),
            builder: (context, reqSnap) {
              if (!reqSnap.hasData) return const Center(child: CircularProgressIndicator());

              final requests = reqSnap.data!.docs.map((doc) => RequestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();

              if (userData.role == 'Technician') {
                return _buildTechnicianView(userData, requests);
              } else {
                return _buildUserView(userData, requests);
              }
            }
          ),
        );
      }
    );
  }

  Widget _buildTechnicianView(UserModel userData, List<RequestModel> requests) {
    int totalAssigned = requests.length;
    int completed = requests.where((r) => r.status == 'Completed').length;
    int pending = requests.where((r) => r.status != 'Completed' && r.status != 'Rejected').length;

    double totalHours = 0;
    int resolvedCount = 0;
    int onTimeCount = 0;

    for (var r in requests) {
      if (r.status == 'Completed') {
        resolvedCount++;
        if (r.completedAt != null) {
          totalHours += r.completedAt!.difference(r.createdAt).inMinutes / 60.0;
        } else {
          totalHours += 4.2;
        }

        if (r.completedAt != null && r.estCompletion != null) {
          try {
            DateFormat format = DateFormat("d-M-yyyy");
            DateTime est = format.parse(r.estCompletion!);
            if (r.completedAt!.isBefore(est) || r.completedAt!.isAtSameMomentAs(est)) {
              onTimeCount++;
            }
          } catch (e) {}
        } else {
          onTimeCount++;
        }
      }
    }

    double avgTime = resolvedCount > 0 ? totalHours / resolvedCount : 0;
    String onTimeRate = resolvedCount > 0 ? "${((onTimeCount / resolvedCount) * 100).toStringAsFixed(0)}%" : "0%";

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(userData),
          _buildStatsGrid('Performance Overview', [
            _buildStatCard(totalAssigned.toString(), 'Assigned Tasks'),
            _buildStatCard(completed.toString(), 'Completed'),
            _buildStatCard(pending.toString(), 'Active/Pending'),
            _buildStatCard("${avgTime.toStringAsFixed(1)}h", 'Avg. Res. Time'),
            _buildStatCard(onTimeRate, 'On-Time Rate'),
          ]),
          _buildInfoSection(userData),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildUserView(UserModel userData, List<RequestModel> requests) {
    int totalRequests = requests.length;
    int completed = requests.where((r) => r.status == 'Completed').length;
    int rejected = requests.where((r) => r.status == 'Rejected').length;
    int active = requests.where((r) => r.status != 'Completed' && r.status != 'Rejected').length;

    // Calculate most reported equipment
    Map<String, int> eqFreq = {};
    for (var r in requests) {
      eqFreq[r.equipmentName] = (eqFreq[r.equipmentName] ?? 0) + 1;
    }
    String mostReported = "-";
    if (eqFreq.isNotEmpty) {
      mostReported = eqFreq.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    }

    // Calculate problem type distribution
    Map<String, int> typeFreq = {};
    for (var r in requests) {
      String type = r.problemType ?? "General";
      typeFreq[type] = (typeFreq[type] ?? 0) + 1;
    }
    var sortedTypes = typeFreq.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(userData),
          _buildStatsGrid('Request Statistics', [
            _buildStatCard(totalRequests.toString(), 'Total Sent'),
            _buildStatCard(active.toString(), 'Active'),
            _buildStatCard(completed.toString(), 'Completed'),
            _buildStatCard(rejected.toString(), 'Rejected'),
          ]),
          
          _buildSummaryCard('Most Reported Machine', [
            Row(
              children: [
                const Icon(Icons.settings_suggest, color: Color(0xFF2463EB), size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mostReported, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Reported ${eqFreq[mostReported] ?? 0} times', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ]),

          _buildSummaryCard('Problem Type Distribution', [
            if (sortedTypes.isEmpty)
              const Text("No data available", style: TextStyle(color: Colors.grey))
            else
              ...sortedTypes.take(3).map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w500)),
                    Text('${entry.value} times', style: const TextStyle(color: Color(0xFF2463EB), fontWeight: FontWeight.bold)),
                  ],
                ),
              )),
          ]),

          _buildInfoSection(userData),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader(UserModel user) {
    final initials = user.name.split(' ').map((e) => e[0]).take(2).join().toUpperCase();
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(0xFFDBEAFE),
            child: Text(initials, style: const TextStyle(color: Color(0xFF2563EB), fontSize: 32, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          Text(user.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${user.role} · ${user.department ?? "General"}', style: const TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(String title, List<Widget> cards) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.5,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: cards,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String val, String label) {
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
          Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2463EB))),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoSection(UserModel user) {
    return Container(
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
          const Text('Personal Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _buildInfoRow('Employee ID', user.employeeId ?? '-'),
          const Divider(height: 32),
          _buildInfoRow('Email Address', user.email),
          const Divider(height: 32),
          _buildInfoRow('Phone Number', user.phone ?? '-'),
          const Divider(height: 32),
          _buildInfoRow('Joining Date', user.joinedDate ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
      ],
    );
  }
}
