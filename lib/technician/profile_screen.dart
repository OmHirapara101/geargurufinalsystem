import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/request_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isProfileInfoSelected = true;
  bool isEditing = false;
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _bioController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final userData = UserModel.fromMap(snapshot.data!.data() as Map<String, dynamic>, snapshot.data!.id);

        if (!isEditing) {
          _nameController.text = userData.name;
          _phoneController.text = userData.phone ?? '';
          _bioController.text = userData.bio ?? '';
        }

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
              'My Profile',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            actions: [
              if (isProfileInfoSelected)
                TextButton(
                  onPressed: () {
                    setState(() {
                      isEditing = !isEditing;
                    });
                  },
                  child: Text(
                    isEditing ? 'Cancel' : 'Edit',
                    style: const TextStyle(color: Color(0xFF2463EB), fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
            child: Column(
              children: [
                _buildHeaderCard(userData),
                _buildStatsBar(user?.uid),
                const SizedBox(height: 16),
                _buildTabSwitcher(),
                const SizedBox(height: 16),
                if (isProfileInfoSelected) ...[
                  _buildProfileContent(userData),
                ] else ...[
                  _buildSecurityContent(),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildHeaderCard(UserModel user) {
    final initials = user.name.split(' ').map((e) => e[0]).take(2).join().toUpperCase();
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24),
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
          Text('${user.role} · ${user.employeeId ?? "TECH-001"}', style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)),
            child: const Text('On Shift', style: TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar(String? uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('requests').where('technicianId', isEqualTo: uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox(height: 100);
        final requests = snapshot.data!.docs.map((doc) => RequestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();

        // 1. Tasks this month
        int monthCount = requests.where((r) => r.createdAt.month == DateTime.now().month && r.createdAt.year == DateTime.now().year).length;

        // 2. Completed count
        int completedCount = requests.where((r) => r.status == 'Completed').length;

        // 3. On-time calculation
        int onTimeCount = 0;
        int resolvedCount = 0;
        for (var r in requests) {
          if (r.status == 'Completed' && r.completionDate != null && r.estCompletion != null) {
            resolvedCount++;
            try {
              DateFormat format = DateFormat("d-M-yyyy");
              DateTime comp = format.parse(r.completionDate!);
              DateTime est = format.parse(r.estCompletion!);
              if (comp.isBefore(est) || comp.isAtSameMomentAs(est)) {
                onTimeCount++;
              }
            } catch (e) {
              onTimeCount++; // Default to on-time if date format fails for demo
            }
          }
        }
        String onTimeRate = resolvedCount > 0 ? "${((onTimeCount / resolvedCount) * 100).toStringAsFixed(0)}%" : "100%";

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1)), bottom: BorderSide(color: Colors.grey.withOpacity(0.1))),
          ),
          child: Row(
            children: [
              _buildStatItem(monthCount.toString(), 'Tasks/Month'),
              _buildStatItem(completedCount.toString(), 'Completed', hasBorder: true),
              _buildStatItem(onTimeRate, 'On-Time'),
            ],
          ),
        );
      }
    );
  }

  Widget _buildTabSwitcher() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Expanded(child: _buildTabButton('Profile Info', isProfileInfoSelected, () => setState(() { isProfileInfoSelected = true; isEditing = false; }))),
            Expanded(child: _buildTabButton('Security', !isProfileInfoSelected, () => setState(() { isProfileInfoSelected = false; isEditing = false; }))),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
        ),
        child: Center(child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.black : Colors.grey))),
      ),
    );
  }

  Widget _buildProfileContent(UserModel user) {
    return Column(
      children: [
        _buildSectionCard(
          'Personal Info',
          isEditing
              ? [
                  _buildEditableField('FULL NAME', _nameController),
                  _buildEditableField('PHONE', _phoneController),
                  _buildEditableField('BIO', _bioController, maxLines: 4),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2463EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('Save Changes', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ]
              : [
                  _buildInfoField('EMAIL', user.email),
                  _buildInfoField('PHONE', user.phone ?? 'Not provided'),
                  _buildInfoField('DEPARTMENT', user.department ?? 'Mechanical Engineering'),
                  _buildInfoField('JOINED', user.joinedDate ?? '15 Jun 2021'),
                  _buildInfoField('SUPERVISOR', user.supervisor ?? 'Om Hirapara'),
                  _buildInfoField('SHIFT', user.shift ?? 'Morning · 06:00 – 14:00'),
                  _buildInfoField('BIO', user.bio ?? 'No bio provided.'),
                ],
        ),
        _buildSectionCard('Skills', [
          Wrap(
            spacing: 8, runSpacing: 10,
            children: (user.skills ?? ['Maintenance']).map((s) => _buildSkillChip(s)).toList(),
          ),
        ]),
      ],
    );
  }

  void _saveProfile() async {
    setState(() => _isLoading = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'name': _nameController.text,
      'phone': _phoneController.text,
      'bio': _bioController.text,
    });
    setState(() {
      _isLoading = false;
      isEditing = false;
    });
  }

  Widget _buildSecurityContent() {
    return _buildSectionCard('Change Password', [
      _buildPasswordField('CURRENT PASSWORD', _currentPasswordController),
      _buildPasswordField('NEW PASSWORD', _newPasswordController),
      _buildPasswordField('CONFIRM NEW PASSWORD', _confirmPasswordController),
      const SizedBox(height: 10),
      SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: _updatePassword,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2463EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text('Update Password', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    ]);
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
      setState(() => _isLoading = false);
    }
  }

  Widget _buildStatItem(String value, String label, {bool hasBorder = false}) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(border: hasBorder ? Border(left: BorderSide(color: Colors.grey.withOpacity(0.1)), right: BorderSide(color: Colors.grey.withOpacity(0.1))) : null),
        child: Column(children: [Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12))]),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), const SizedBox(height: 20), ...children]),
    );
  }

  Widget _buildInfoField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF1E293B))),
      ]),
    );
  }

  Widget _buildEditableField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0)))),
        ),
      ]),
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: true,
          decoration: InputDecoration(hintText: '********', contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0)))),
        ),
      ]),
    );
  }

  Widget _buildSkillChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: const TextStyle(color: Color(0xFF2563EB), fontSize: 13, fontWeight: FontWeight.w500)),
    );
  }
}
