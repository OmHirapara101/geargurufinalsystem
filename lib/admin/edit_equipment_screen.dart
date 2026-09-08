import 'package:flutter/material.dart';
import '../models/equipment_model.dart';
import '../services/database_service.dart';

class EditEquipmentScreen extends StatefulWidget {
  final EquipmentModel? equipment;
  const EditEquipmentScreen({super.key, this.equipment});

  @override
  State<EditEquipmentScreen> createState() => _EditEquipmentScreenState();
}

class _EditEquipmentScreenState extends State<EditEquipmentScreen> {
  final DatabaseService _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _idController;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _serialController;
  late TextEditingController _locationController;
  late TextEditingController _purchaseDateController;
  late TextEditingController _warrantyExpiryController;
  late TextEditingController _serviceDueController;
  late TextEditingController _notesController;

  String selectedCategory = 'Mechanical';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.equipment?.name ?? '');
    _idController = TextEditingController(text: widget.equipment?.id ?? '');
    _brandController = TextEditingController(text: widget.equipment?.brand ?? '');
    _modelController = TextEditingController(text: widget.equipment?.model ?? '');
    _serialController = TextEditingController(text: widget.equipment?.serial ?? '');
    _locationController = TextEditingController(text: widget.equipment?.location ?? '');
    _purchaseDateController = TextEditingController(text: widget.equipment?.purchaseDate ?? '');
    _warrantyExpiryController = TextEditingController(text: widget.equipment?.warrantyExpiry ?? '');
    _serviceDueController = TextEditingController(text: widget.equipment?.nextServiceDue ?? '');
    _notesController = TextEditingController(text: widget.equipment?.notes ?? '');
    
    if (widget.equipment != null) {
      selectedCategory = widget.equipment!.category;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _serialController.dispose();
    _locationController.dispose();
    _purchaseDateController.dispose();
    _warrantyExpiryController.dispose();
    _serviceDueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveEquipment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final equipment = EquipmentModel(
        id: _idController.text,
        name: _nameController.text,
        category: selectedCategory,
        brand: _brandController.text,
        model: _modelController.text,
        serial: _serialController.text,
        location: _locationController.text,
        status: widget.equipment?.status ?? 'Operational',
        purchaseDate: _purchaseDateController.text,
        warrantyExpiry: _warrantyExpiryController.text,
        nextServiceDue: _serviceDueController.text,
        notes: _notesController.text,
      );

      try {
        if (widget.equipment == null) {
          await _db.addEquipment(equipment);
        } else {
          await _db.updateEquipment(equipment);
        }
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      } finally {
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
        title: Text(
          widget.equipment == null ? 'Add Equipment' : 'Edit Equipment',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              if (widget.equipment != null)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Editing: ${widget.equipment!.id}',
                      style: const TextStyle(
                        color: Color(0xFF1E40AF),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              
              _buildSection(
                'BASIC INFO',
                [
                  _buildTextField('EQUIPMENT NAME *', _nameController),
                  _buildTextField('EQUIPMENT ID', _idController),
                  _buildDropdownField('CATEGORY *', ['Mechanical', 'Electrical', 'HVAC', 'Machinery', 'Plumbing', 'Networking', 'Safety', 'General'], selectedCategory, (val) {
                    setState(() => selectedCategory = val!);
                  }),
                  _buildTextField('BRAND / MANUFACTURER', _brandController),
                  _buildTextField('MODEL NUMBER', _modelController),
                  _buildTextField('SERIAL NUMBER', _serialController),
                ],
              ),
              
              _buildSection(
                'LOCATION & ASSIGNMENT',
                [
                  _buildTextField('LOCATION / DEPARTMENT', _locationController),
                ],
              ),
              
              _buildSection(
                'DATES',
                [
                  _buildDateField('PURCHASE DATE', _purchaseDateController),
                  _buildDateField('WARRANTY EXPIRY', _warrantyExpiryController),
                  _buildDateField('NEXT SERVICE DUE', _serviceDueController),
                ],
              ),
              
              _buildSection(
                'NOTES',
                [
                  _buildTextField('NOTES', _notesController, maxLines: 3),
                ],
              ),
              
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _saveEquipment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2463EB),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          widget.equipment == null ? 'Add Equipment' : 'Save Changes', 
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel', style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, letterSpacing: 1.1, fontSize: 13)),
          const Divider(height: 32, color: Color(0xFFF1F5F9)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            validator: (val) => val!.isEmpty ? 'Required' : null,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String label, List<String> items, String value, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: items.contains(value) ? value : items[0],
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            readOnly: true,
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setState(() {
                  controller.text = "${picked.day}-${picked.month}-${picked.year}";
                });
              }
            },
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20, color: Colors.black87),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            ),
          ),
        ],
      ),
    );
  }
}
