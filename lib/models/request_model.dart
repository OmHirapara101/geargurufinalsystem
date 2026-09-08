import 'package:cloud_firestore/cloud_firestore.dart';

class RequestModel {
  final String id;
  final String title;
  final String description;
  final String equipmentId;
  final String equipmentName;
  final String? department;
  final String requesterId;
  final String requesterName;
  final String? technicianId;
  final String? technicianName;
  final String status;
  final String type;
  final String priority;
  final String? problemType;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? estCompletion;
  final String? completionDate;
  final String? notes;
  final String? rejectionReason;

  RequestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.equipmentId,
    required this.equipmentName,
    this.department,
    required this.requesterId,
    required this.requesterName,
    this.technicianId,
    this.technicianName,
    required this.status,
    required this.type,
    required this.priority,
    this.problemType,
    required this.createdAt,
    this.completedAt,
    this.estCompletion,
    this.completionDate,
    this.notes,
    this.rejectionReason,
  });

  factory RequestModel.fromMap(Map<String, dynamic> map, String id) {
    return RequestModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      equipmentId: map['equipmentId'] ?? '',
      equipmentName: map['equipmentName'] ?? '',
      department: map['department'],
      requesterId: map['requesterId'] ?? '',
      requesterName: map['requesterName'] ?? '',
      technicianId: map['technicianId'],
      technicianName: map['technicianName'],
      status: map['status'] ?? 'Pending',
      type: map['type'] ?? 'Breakdown',
      priority: map['priority'] ?? 'Medium',
      problemType: map['problemType'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      completedAt: map['completedAt'] != null ? (map['completedAt'] as Timestamp).toDate() : null,
      estCompletion: map['estCompletion'],
      completionDate: map['completionDate'],
      notes: map['notes'],
      rejectionReason: map['rejectionReason'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'equipmentId': equipmentId,
      'equipmentName': equipmentName,
      'department': department,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'technicianId': technicianId,
      'technicianName': technicianName,
      'status': status,
      'type': type,
      'priority': priority,
      'problemType': problemType,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'estCompletion': estCompletion,
      'completionDate': completionDate,
      'notes': notes,
      'rejectionReason': rejectionReason,
    };
  }
}
