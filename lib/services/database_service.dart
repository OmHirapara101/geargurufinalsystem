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

  Future<void> addRequestAndAutoAssign(RequestModel request, String equipmentCategory) async {
    // 1. Find all technicians in the relevant department
    QuerySnapshot techSnapshot = await _db.collection('users')
        .where('role', isEqualTo: 'Technician')
        .where('department', isEqualTo: equipmentCategory)
        .get();

    String? targetTechId;
    String? targetTechName;

    // 2. Find a technician with less than 3 active tasks
    for (var techDoc in techSnapshot.docs) {
      QuerySnapshot tasksSnapshot = await _db.collection('requests')
          .where('technicianId', isEqualTo: techDoc.id)
          .where('status', whereNotIn: ['Completed', 'Rejected'])
          .get();

      if (tasksSnapshot.docs.length < 3) {
        targetTechId = techDoc.id;
        targetTechName = techDoc['name'];
        break;
      }
    }

    // 3. Create the request with assignment if a technician was found
    Map<String, dynamic> requestData = request.toMap();
    if (targetTechId != null) {
      requestData['technicianId'] = targetTechId;
      requestData['technicianName'] = targetTechName;
      requestData['status'] = 'Assigned';
    }

    await _db.collection('requests').add(requestData);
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
