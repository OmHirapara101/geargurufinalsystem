class EquipmentModel {
  final String id;
  final String name;
  final String category;
  final String brand;
  final String model;
  final String serial;
  final String location;
  final String status;
  final String purchaseDate;
  final String warrantyExpiry;
  final String nextServiceDue;
  final String notes;

  EquipmentModel({
    required this.id,
    required this.name,
    required this.category,
    required this.brand,
    required this.model,
    required this.serial,
    required this.location,
    required this.status,
    required this.purchaseDate,
    required this.warrantyExpiry,
    required this.nextServiceDue,
    required this.notes,
  });

  factory EquipmentModel.fromMap(Map<String, dynamic> map, String id) {
    return EquipmentModel(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      serial: map['serial'] ?? '',
      location: map['location'] ?? '',
      status: map['status'] ?? 'Operational',
      purchaseDate: map['purchaseDate'] ?? '',
      warrantyExpiry: map['warrantyExpiry'] ?? '',
      nextServiceDue: map['nextServiceDue'] ?? '',
      notes: map['notes'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'brand': brand,
      'model': model,
      'serial': serial,
      'location': location,
      'status': status,
      'purchaseDate': purchaseDate,
      'warrantyExpiry': warrantyExpiry,
      'nextServiceDue': nextServiceDue,
      'notes': notes,
    };
  }
}
