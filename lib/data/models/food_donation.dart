class FoodDonation {
  final String? id;
  final String userId;
  final String foodName;
  final String description;
  final double quantity;
  final String unit; // kg, liters, pieces, etc.
  final String? imagePath;
  final DateTime availableDate;
  final String status; // 'available', 'requested', 'donated'
  final String? ngoId;
  final String? ngoName;
  final DateTime createdAt;
  final String address;
  final double? latitude;
  final double? longitude;

  FoodDonation({
    this.id,
    required this.userId,
    required this.foodName,
    required this.description,
    required this.quantity,
    required this.unit,
    this.imagePath,
    required this.availableDate,
    this.status = 'available',
    this.ngoId,
    this.ngoName,
    required this.createdAt,
    required this.address,
    this.latitude,
    this.longitude,
  });

  FoodDonation copyWith({
    String? id,
    String? userId,
    String? foodName,
    String? description,
    double? quantity,
    String? unit,
    String? imagePath,
    DateTime? availableDate,
    String? status,
    String? ngoId,
    String? ngoName,
    DateTime? createdAt,
    String? address,
    double? latitude,
    double? longitude,
  }) {
    return FoodDonation(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      foodName: foodName ?? this.foodName,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      imagePath: imagePath ?? this.imagePath,
      availableDate: availableDate ?? this.availableDate,
      status: status ?? this.status,
      ngoId: ngoId ?? this.ngoId,
      ngoName: ngoName ?? this.ngoName,
      createdAt: createdAt ?? this.createdAt,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'foodName': foodName,
      'description': description,
      'quantity': quantity,
      'unit': unit,
      'imagePath': imagePath,
      'availableDate': availableDate.toIso8601String(),
      'status': status,
      'ngoId': ngoId,
      'ngoName': ngoName,
      'createdAt': createdAt.toIso8601String(),
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory FoodDonation.fromMap(Map<String, dynamic> map) {
    return FoodDonation(
      id: map['id'],
      userId: map['userId'],
      foodName: map['foodName'],
      description: map['description'],
      quantity: map['quantity'],
      unit: map['unit'],
      imagePath: map['imagePath'],
      availableDate: DateTime.parse(map['availableDate']),
      status: map['status'] ?? 'available',
      ngoId: map['ngoId'],
      ngoName: map['ngoName'],
      createdAt: DateTime.parse(map['createdAt']),
      address: map['address'],
      latitude: map['latitude'],
      longitude: map['longitude'],
    );
  }
}
