class Product {
  final String? id;
  final String name;
  final DateTime expiryDate;
  final String category; // 'grocery', 'household', 'medicine'
  final String? subCategory; // 'vegetable'
  final String? imagePath;
  final DateTime scannedDate;
  final double confidence;
  final String? notes;
  final double? price; // Price in user's currency
  final bool isConsumed; // Whether the product was consumed before expiry

  Product({
    this.id,
    required this.name,
    required this.expiryDate,
    required this.category,
    this.subCategory,
    this.imagePath,
    DateTime? scannedDate,
    this.confidence = 0.0,
    this.notes,
    this.price,
    this.isConsumed = false,
  }) : scannedDate = scannedDate ?? DateTime.now();

  // Calculate days until expiry
  int get daysUntilExpiry {
    final now = DateTime.now();
    final difference = expiryDate.difference(DateTime(now.year, now.month, now.day));
    return difference.inDays;
  }

  // Check if product is expired
  bool get isExpired => daysUntilExpiry < 0;

  // Check if product is expiring soon (within 3 days)
  bool get isExpiringSoon => daysUntilExpiry >= 0 && daysUntilExpiry <= 3;

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'expiryDate': expiryDate.toIso8601String(),
      'category': category,
      'subCategory': subCategory,
      'imagePath': imagePath,
      'scannedDate': scannedDate.toIso8601String(),
      'confidence': confidence,
      'notes': notes,
      'price': price,
      'isConsumed': isConsumed ? 1 : 0,
    };
  }

  // Create from Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String?,
      name: map['name'] as String,
      expiryDate: DateTime.parse(map['expiryDate'] as String),
      category: map['category'] as String? ?? 'grocery',
      subCategory: map['subCategory'] as String?,
      imagePath: map['imagePath'] as String?,
      scannedDate: DateTime.parse(map['scannedDate'] as String),
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
      notes: map['notes'] as String?,
      price: (map['price'] as num?)?.toDouble(),
      isConsumed: (map['isConsumed'] as int?) == 1,
    );
  }

  // Copy with method for updates
  Product copyWith({
    String? id,
    String? name,
    DateTime? expiryDate,
    String? category,
    String? subCategory,
    String? imagePath,
    DateTime? scannedDate,
    double? confidence,
    String? notes,
    double? price,
    bool? isConsumed,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      expiryDate: expiryDate ?? this.expiryDate,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      imagePath: imagePath ?? this.imagePath,
      scannedDate: scannedDate ?? this.scannedDate,
      confidence: confidence ?? this.confidence,
      notes: notes ?? this.notes,
      price: price ?? this.price,
      isConsumed: isConsumed ?? this.isConsumed,
    );
  }
}
