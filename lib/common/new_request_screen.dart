import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/request_model.dart';
import '../services/database_service.dart';

class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  final DatabaseService _db = DatabaseService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  
  String? selectedEquipmentId;
  String? selectedEquipmentName;
  String? selectedEquipmentCategory;
  String selectedType = 'Breakdown';
  String selectedPriority = 'Medium';
  String selectedProblem = 'Mechanical Failure';
  bool _isLoading = false;

  final List<String> problemsList = [
    'Mechanical Failure',
    'Electrical Short',
    'Oil Leak',
    'Overheating',
    'Abnormal Noise',
    'Sensor Malfunction',
    'General Maintenance',
    'Plumbing Issue',
    'Network Error',
    'Safety Concern',
    'Other'
  ];

  final Map<String, String> problemToDept = {
    'Mechanical Failure': 'Mechanical',
    'Electrical Short': 'Electrical',
    'Oil Leak': 'Mechanical',
    'Overheating': 'HVAC',
    'Abnormal Noise': 'Machinery',
    'Sensor Malfunction': 'Electrical',
    'General Maintenance': 'General',
    'Plumbing Issue': 'Plumbing',
    'Network Error': 'Networking',
    'Safety Concern': 'Safety',
    'Other': 'General'
  };

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submitRequest() async {
    if (_titleController.text.isEmpty || selectedEquipmentId == null || _descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user?.uid).get();
      final userName = userDoc.data()?['name'] ?? 'Unknown User';

      // Determine target department based on problem type
      String targetDept = problemToDept[selectedProblem] ?? 'General';

      final request = RequestModel(
        id: 'REQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        title: _titleController.text,
        description: _descController.text,
        equipmentId: selectedEquipmentId!,
        equipmentName: selectedEquipmentName!,
        department: targetDept, // Set the request department based on the problem
        requesterId: user!.uid,
        requesterName: userName,
        status: 'Pending',
        type: selectedType,
        priority: selectedPriority,
        problemType: selectedProblem,
        createdAt: DateTime.now(),
      );

      // Auto-assign based on the target department derived from the problem
      bool wasAssigned = await _db.addRequestAndAutoAssign(request, targetDept);
      
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(wasAssigned 
            ? 'Request submitted and auto-assigned to $targetDept tech!' 
            : 'Request submitted! No available $targetDept tech (< 3 tasks). Pending manual assignment.'),
          backgroundColor: wasAssigned ? Colors.green : Colors.orange,
          duration: const Duration(seconds: 4),
        )
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'New Maintenance Request',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Request Title *'),
              _buildTextField(_titleController, 'Briefly describe the issue...'),
              const SizedBox(height: 24),

              _buildLabel('Problem Type *'),
              _buildSimpleDropdown(
                value: selectedProblem,
                items: problemsList,
                onChanged: (val) => setState(() => selectedProblem = val!),
              ),
              const SizedBox(height: 24),
              
              _buildLabel('Equipment *'),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('equipment').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const LinearProgressIndicator();
                  final equipmentDocs = snapshot.data!.docs;
                  return _buildDropdown(
                    hint: 'Select equipment...',
                    value: selectedEquipmentId,
                    items: equipmentDocs.map((doc) => {'id': doc.id, 'name': doc['name'] as String}).toList(),
                    onChanged: (val) {
                      final doc = equipmentDocs.firstWhere((e) => e.id == val);
                      setState(() {
                        selectedEquipmentId = val;
                        selectedEquipmentName = doc['name'];
                        selectedEquipmentCategory = doc['category'];
                      });
                    },
                  );
                }
              ),
              const SizedBox(height: 24),
              
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Type'),
                        _buildSimpleDropdown(
                          value: selectedType,
                          items: ['Breakdown', 'Preventive', 'Corrective'],
                          onChanged: (val) => setState(() => selectedType = val!),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Priority'),
                        _buildSimpleDropdown(
                          value: selectedPriority,
                          items: ['Low', 'Medium', 'High', 'Urgent'],
                          onChanged: (val) => setState(() => selectedPriority = val!),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              _buildLabel('Description *'),
              _buildTextField(_descController, 'Describe the issue in detail...', maxLines: 5),
              const SizedBox(height: 40),
              
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2463EB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Submit Request',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        contentPadding: const EdgeInsets.all(16),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      ),
    );
  }

  Widget _buildDropdown({
    String? hint,
    String? value,
    required List<Map<String, String>> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: hint != null ? Text(hint, style: TextStyle(color: Colors.grey[400], fontSize: 14)) : null,
          isExpanded: true,
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item['id'],
              child: Text(item['name']!, style: const TextStyle(fontSize: 15)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSimpleDropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: const TextStyle(fontSize: 15)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
