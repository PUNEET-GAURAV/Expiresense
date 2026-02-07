import 'dart:math' as math;

class NGO {
  final String id;
  final String name;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final String contactPhone;
  final String? contactEmail;
  final String? logoUrl;
  final bool isVerified;
  final DateTime registeredAt;

  NGO({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.contactPhone,
    this.contactEmail,
    this.logoUrl,
    this.isVerified = false,
    required this.registeredAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'contactPhone': contactPhone,
      'contactEmail': contactEmail,
      'logoUrl': logoUrl,
      'isVerified': isVerified ? 1 : 0,
      'registeredAt': registeredAt.toIso8601String(),
    };
  }

  factory NGO.fromMap(Map<String, dynamic> map) {
    return NGO(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      address: map['address'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      contactPhone: map['contactPhone'],
      contactEmail: map['contactEmail'],
      logoUrl: map['logoUrl'],
      isVerified: map['isVerified'] == 1,
      registeredAt: DateTime.parse(map['registeredAt']),
    );
  }

  // Calculate distance from user location (in km)
  double distanceFrom(double userLat, double userLon) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 - 
        (math.cos((latitude - userLat) * p) / 2) +
        (math.cos(userLat * p) * math.cos(latitude * p) * 
        (1 - math.cos((longitude - userLon) * p)) / 2);
    return 12742 * math.asin(math.sqrt(a)); // 2 * R; R = 6371 km
  }
}
