import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/equipment_model.dart';
import 'edit_equipment_screen.dart';

class EquipmentDetailsScreen extends StatelessWidget {
  final String id;
  const EquipmentDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('equipment').doc(id).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        if (!snapshot.data!.exists) return const Scaffold(body: Center(child: Text("Equipment not found")));

        final eq = EquipmentModel.fromMap(snapshot.data!.data() as Map<String, dynamic>, snapshot.data!.id);

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Equipment Details', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Color(0xFF2463EB)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EditEquipmentScreen(equipment: eq))),
              )
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(eq),
                _buildInfoCard('Technical Specs', [
                  _buildDetailRow('Brand', eq.brand),
                  _buildDetailRow('Model', eq.model),
                  _buildDetailRow('Serial', eq.serial),
                  _buildDetailRow('Category', eq.category),
                ]),
                _buildInfoCard('Maintenance Info', [
                  _buildDetailRow('Purchase Date', eq.purchaseDate),
                  _buildDetailRow('Warranty Expiry', eq.warrantyExpiry),
                  _buildDetailRow('Next Service', eq.nextServiceDue),
                ]),
                _buildInfoCard('Notes', [
                  Text(eq.notes, style: const TextStyle(color: Colors.grey, height: 1.5)),
                ]),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildHeader(EquipmentModel eq) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.settings_outlined, size: 48, color: Colors.black87),
          ),
          const SizedBox(height: 16),
          Text(eq.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${eq.id} · ${eq.location}', style: const TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: eq.status == 'Operational' ? const Color(0xFFDCFCE7) : const Color(0xFFFCE7F3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              eq.status,
              style: TextStyle(color: eq.status == 'Operational' ? const Color(0xFF16A34A) : const Color(0xFFDB2777), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Divider(height: 32, color: Color(0xFFF1F5F9)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
