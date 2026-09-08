import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'user_details_screen.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final AuthService _authService = AuthService();
  String? expandedSection;
  bool _isCreatingUser = false;

  final List<String> _allDepartments = [
    'Mechanical',
    'Electrical',
    'HVAC',
    'Machinery',
    'Plumbing',
    'Networking',
    'Safety',
    'General'
  ];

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
        title: const Text('Teams & Users', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _showAddUserDialog,
            child: const Text('+ Add', style: TextStyle(color: Color(0xFF2463EB), fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final allUsers = snapshot.data!.docs;
          final technicians = allUsers.where((u) => u['role'] == 'Technician').toList();
          final regularUsers = allUsers.where((u) => u['role'] == 'User').toList();

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildSummaryRow(technicians.length, regularUsers.length),
                
                // Show all defined departments
                ..._allDepartments.map((dept) {
                  final deptMembers = technicians.where((t) => t['department'] == dept).toList();
                  return _buildDynamicTeamSection(dept, deptMembers, _getDeptIcon(dept));
                }),

                // Regular Users Section
                _buildRegularUsersSection(regularUsers),
                
                const SizedBox(height: 20),
              ],
            ),
          );
        }
      ),
    );
  }

  IconData _getDeptIcon(String dept) {
    switch (dept) {
      case 'Mechanical': return Icons.settings_applications;
      case 'Electrical': return Icons.bolt;
      case 'HVAC': return Icons.thermostat;
      case 'Plumbing': return Icons.plumbing;
      case 'Machinery': return Icons.precision_manufacturing;
      case 'Networking': return Icons.router;
      case 'Safety': return Icons.security;
      default: return Icons.engineering_outlined;
    }
  }

  Widget _buildDynamicTeamSection(String teamName, List<QueryDocumentSnapshot> members, IconData icon) {
    String sectionId = 'tech_$teamName';
    bool isExpanded = expandedSection == sectionId;
    
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.white,
          child: Column(
            children: [
              ListTile(
                onTap: () => setState(() => expandedSection = isExpanded ? null : sectionId),
                leading: Icon(icon, color: const Color(0xFF2463EB)),
                title: Text('$teamName Team', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${members.length} Technicians', style: const TextStyle(fontSize: 12)),
                trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
              ),
              if (isExpanded)
                Column(
                  children: members.isEmpty 
                    ? [const Padding(padding: EdgeInsets.all(16), child: Text("No technicians in this team", style: TextStyle(color: Colors.grey, fontSize: 13)))]
                    : members.map((doc) => _buildUserListTile(doc)).toList(),
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(int techCount, int userCount) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('requests').snapshots(),
      builder: (context, reqSnapshot) {
        int totalTasks = 0;
        if (reqSnapshot.hasData) {
          totalTasks = reqSnapshot.data!.docs.where((d) => d['status'] != 'Completed' && d['status'] != 'Rejected').length;
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              _buildSummaryItem(techCount.toString(), 'Techs'),
              const SizedBox(width: 12),
              _buildSummaryItem(userCount.toString(), 'Users'),
              const SizedBox(width: 12),
              _buildSummaryItem(techCount.toString(), 'On Shift'),
              const SizedBox(width: 12),
              _buildSummaryItem(totalTasks.toString(), 'Tasks'),
            ],
          ),
        );
      }
    );
  }

  Widget _buildSummaryItem(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildRegularUsersSection(List<QueryDocumentSnapshot> members) {
    String sectionId = 'regular_users';
    bool isExpanded = expandedSection == sectionId;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.white,
          child: Column(
            children: [
              ListTile(
                onTap: () => setState(() => expandedSection = isExpanded ? null : sectionId),
                leading: const Icon(Icons.person_outline, color: Colors.orange),
                title: const Text('Regular Users', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${members.length} Staff & Requesters', style: const TextStyle(fontSize: 12)),
                trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
              ),
              if (isExpanded)
                Column(
                  children: members.map((doc) => _buildUserListTile(doc)).toList(),
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserListTile(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final uid = doc.id;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('requests').where('technicianId', isEqualTo: uid).snapshots(),
      builder: (context, snapshot) {
        int taskCount = snapshot.hasData ? snapshot.data!.docs.where((d) => d['status'] != 'Completed' && d['status'] != 'Rejected').length : 0;
        
        return ListTile(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => UserDetailsScreen(uid: uid)),
            );
          },
          leading: CircleAvatar(
            backgroundColor: const Color(0xFFF1F5F9),
            child: Text(data['name'][0].toUpperCase(), style: const TextStyle(color: Color(0xFF2463EB), fontWeight: FontWeight.bold)),
          ),
          title: Text(data['name'], style: const TextStyle(fontWeight: FontWeight.w500)),
          subtitle: Text("${data['email']}${data['role'] == 'Technician' ? ' · $taskCount tasks' : ''}", style: const TextStyle(fontSize: 12)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: data['role'] == 'Technician' ? const Color(0xFFEFF6FF) : const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              data['role'],
              style: TextStyle(
                color: data['role'] == 'Technician' ? const Color(0xFF2563EB) : Colors.orange[800],
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }
    );
  }

  void _showAddUserDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final empIdController = TextEditingController();
    String role = 'Technician';
    String dept = 'Mechanical';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Add New Account", style: TextStyle(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: _isCreatingUser 
                ? const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))
                : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: role,
                    items: ['Technician', 'User'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (val) => setDialogState(() => role = val!),
                    decoration: const InputDecoration(labelText: "Role", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextField(controller: nameController, decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  TextField(controller: empIdController, decoration: const InputDecoration(labelText: "Employee ID", border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  TextField(
                    controller: phoneController, 
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: "Phone Number", border: OutlineInputBorder()),
                    onChanged: (v) => setDialogState(() {}),
                  ),
                  if (role == 'Technician') ...[
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: dept,
                      items: _allDepartments.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (val) => dept = val!,
                      decoration: const InputDecoration(labelText: "Department", border: OutlineInputBorder()),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      children: [
                        const Text("Default Password Format:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          _generatePassword(nameController.text, phoneController.text),
                          style: const TextStyle(fontSize: 16, color: Color(0xFF2463EB), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
              ElevatedButton(
                onPressed: _isCreatingUser ? null : () async {
                  if (nameController.text.isNotEmpty && emailController.text.isNotEmpty && phoneController.text.length >= 4 && empIdController.text.isNotEmpty) {
                    setDialogState(() => _isCreatingUser = true);
                    
                    String password = _generatePassword(nameController.text, phoneController.text);
                    
                    String? uid = await _authService.registerNewUser(emailController.text.trim(), password);
                    
                    if (uid != null) {
                      await FirebaseFirestore.instance.collection('users').doc(uid).set({
                        'name': nameController.text.trim(),
                        'email': emailController.text.trim(),
                        'phone': phoneController.text.trim(),
                        'employeeId': empIdController.text.trim(),
                        'role': role,
                        'department': role == 'Technician' ? dept : 'General',
                        'joinedDate': DateFormat('dd MMM yyyy').format(DateTime.now()),
                      });
                      
                      setDialogState(() => _isCreatingUser = false);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created successfully!')));
                    } else {
                      setDialogState(() => _isCreatingUser = false);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to create account.')));
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields correctly')));
                  }
                },
                child: const Text("Create"),
              ),
            ],
          );
        }
      ),
    );
  }

  String _generatePassword(String name, String phone) {
    if (name.isEmpty || phone.length < 4) return "Name + @ + 4 digits";
    String firstName = name.split(' ')[0];
    String phoneDigits = phone.replaceAll(RegExp(r'\D'), '').substring(0, 4);
    return "$firstName@$phoneDigits";
  }
}
