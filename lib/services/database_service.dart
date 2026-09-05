import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/equipment_model.dart';
import '../models/request_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Equipment
  Stream<List<EquipmentModel>> getEquipment() {
    return _db.collection('equipment').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => EquipmentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList());
  }

  Future<void> addEquipment(EquipmentModel equipment) {
    return _db.collection('equipment').add(equipment.toMap());
  }

  Future<void> updateEquipment(EquipmentModel equipment) {
    return _db.collection('equipment').doc(equipment.id).update(equipment.toMap());
  }

  // Requests
  Stream<List<RequestModel>> getRequests() {
    return _db.collection('requests').orderBy('createdAt', descending: true).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => RequestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList());
  }

  Future<void> addRequest(RequestModel request) {
    return _db.collection('requests').add(request.toMap());
  }

  Future<void> updateRequestStatus(String id, String status, {String? notes, String? completionDate}) {
    Map<String, dynamic> data = {'status': status};
    if (notes != null) data['notes'] = notes;
    if (completionDate != null) data['completionDate'] = completionDate;
    return _db.collection('requests').doc(id).update(data);
  }

  Future<void> assignTechnician(String requestId, String techId, String techName) {
    return _db.collection('requests').doc(requestId).update({
      'technicianId': techId,
      'technicianName': techName,
      'status': 'Assigned'
    });
  }
}
