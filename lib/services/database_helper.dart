import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../data/models/product.dart';
import '../data/models/food_donation.dart';
import '../data/models/ngo.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expiry_guard.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE products ADD COLUMN category TEXT DEFAULT "grocery"');
      await db.execute('ALTER TABLE products ADD COLUMN subCategory TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE products ADD COLUMN price REAL');
      await db.execute('ALTER TABLE products ADD COLUMN isConsumed INTEGER DEFAULT 0');
    }
    if (oldVersion < 4) {
      // Create food_donations table
      await db.execute('''
        CREATE TABLE food_donations (
          id TEXT PRIMARY KEY,
          userId TEXT NOT NULL,
          foodName TEXT NOT NULL,
          description TEXT NOT NULL,
          quantity REAL NOT NULL,
          unit TEXT NOT NULL,
          imagePath TEXT,
          availableDate TEXT NOT NULL,
          status TEXT DEFAULT 'available',
          ngoId TEXT,
          ngoName TEXT,
          createdAt TEXT NOT NULL,
          address TEXT NOT NULL,
          latitude REAL,
          longitude REAL
        )
      ''');

      // Create ngos table
      await db.execute('''
        CREATE TABLE ngos (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          description TEXT NOT NULL,
          address TEXT NOT NULL,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          contactPhone TEXT NOT NULL,
          contactEmail TEXT,
          logoUrl TEXT,
          isVerified INTEGER DEFAULT 0,
          registeredAt TEXT NOT NULL
        )
      ''');

      // Insert sample NGOs
      await _insertSampleNGOs(db);
    }
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';

    await db.execute('''
      CREATE TABLE products (
        id $idType,
        name $textType,
        expiryDate $textType,
        category TEXT DEFAULT "grocery",
        subCategory TEXT,
        imagePath TEXT,
        scannedDate $textType,
        confidence $realType,
        notes TEXT,
        price REAL,
        isConsumed INTEGER DEFAULT 0
      )
    ''');

    // Create index on expiry date for faster queries
    await db.execute('''
      CREATE INDEX idx_expiry_date ON products(expiryDate)
    ''');

    // Create food_donations table
    await db.execute('''
      CREATE TABLE food_donations (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        foodName TEXT NOT NULL,
        description TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        imagePath TEXT,
        availableDate TEXT NOT NULL,
        status TEXT DEFAULT 'available',
        ngoId TEXT,
        ngoName TEXT,
        createdAt TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL,
        longitude REAL
      )
    ''');

    // Create ngos table
    await db.execute('''
      CREATE TABLE ngos (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        contactPhone TEXT NOT NULL,
        contactEmail TEXT,
        logoUrl TEXT,
        isVerified INTEGER DEFAULT 0,
        registeredAt TEXT NOT NULL
      )
    ''');

    // Insert sample NGOs
    await _insertSampleNGOs(db);
  }

  Future<void> _insertSampleNGOs(Database db) async {
    final sampleNGOs = [
      {
        'id': 'ngo_1',
        'name': 'Food Bank India',
        'description': 'Distributing surplus food to underprivileged communities',
        'address': 'Delhi, India',
        'latitude': 28.6139,
        'longitude': 77.2090,
        'contactPhone': '+91-11-12345678',
        'contactEmail': 'contact@foodbankindia.org',
        'logoUrl': null,
        'isVerified': 1,
        'registeredAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'ngo_2',
        'name': 'Feeding India',
        'description': 'Fighting hunger and food wastage across India',
        'address': 'Mumbai, India',
        'latitude': 19.0760,
        'longitude': 72.8777,
        'contactPhone': '+91-22-87654321',
        'contactEmail': 'help@feedingindia.org',
        'logoUrl': null,
        'isVerified': 1,
        'registeredAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'ngo_3',
        'name': 'Annakshetra',
        'description': 'Zero hunger initiative for street children and elderly',
        'address': 'Bangalore, India',
        'latitude': 12.9716,
        'longitude': 77.5946,
        'contactPhone': '+91-80-11223344',
        'contactEmail': 'info@annakshetra.org',
        'logoUrl': null,
        'isVerified': 1,
        'registeredAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'ngo_ranchi_1',
        'name': 'Sunmargam Foundation',
        'description': 'Social services focusing on food and cloth donation for the needy in Ranchi.',
        'address': 'Chandwe Dam Side, Kanke Road, Ranchi, Jharkhand',
        'latitude': 23.4131,
        'longitude': 85.3194,
        'contactPhone': '+91-651-1234567',
        'contactEmail': 'sunmargam@ranchi.org',
        'logoUrl': null,
        'isVerified': 1,
        'registeredAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'ngo_ranchi_2',
        'name': 'Jharkhand Swabhiman',
        'description': 'Non-profit organization helping deprived sections without discrimination.',
        'address': 'Church Road, Ranchi, Jharkhand',
        'latitude': 23.3642,
        'longitude': 85.3340,
        'contactPhone': '+91-651-7654321',
        'contactEmail': 'info@jharkhandswabhiman.ngo',
        'logoUrl': null,
        'isVerified': 1,
        'registeredAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'ngo_ranchi_3',
        'name': 'Paradise Ranchi',
        'description': 'Food for the Hungry mission, actively fighting against hunger in Ranchi.',
        'address': 'Patel Nagar Main Road, Hatia, Ranchi, Jharkhand',
        'latitude': 23.3150,
        'longitude': 85.2980,
        'contactPhone': '+91-9988776655',
        'contactEmail': 'mission@paradiseranchi.org',
        'logoUrl': null,
        'isVerified': 1,
        'registeredAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'ngo_ranchi_4',
        'name': 'Bhartiya Lok Kalyan Sansthan',
        'description': 'Working in healthcare and livelihood generation in rural Jharkhand.',
        'address': 'Near Power House Railway Crossing, Chutia, Ranchi',
        'latitude': 23.3520,
        'longitude': 85.3400,
        'contactPhone': '+91-651-11223344',
        'contactEmail': 'blks@ranchi.in',
        'logoUrl': null,
        'isVerified': 1,
        'registeredAt': DateTime.now().toIso8601String(),
      },
    ];

    for (final ngo in sampleNGOs) {
      await db.insert('ngos', ngo, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  // Insert product
  Future<String> insertProduct(Product product) async {
    final db = await database;
    final id = product.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final productWithId = product.copyWith(id: id);
    
    await db.insert(
      'products',
      productWithId.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    
    return id;
  }

  // Get all products
  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final result = await db.query(
      'products',
      orderBy: 'expiryDate ASC',
    );
    
    return result.map((map) => Product.fromMap(map)).toList();
  }

  // Get product by ID
  Future<Product?> getProduct(String id) async {
    final db = await database;
    final maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  // Get products expiring soon (within days)
  Future<List<Product>> getProductsExpiringSoon(int days) async {
    final db = await database;
    final now = DateTime.now();
    final futureDate = now.add(Duration(days: days));
    
    final result = await db.query(
      'products',
      where: 'expiryDate BETWEEN ? AND ?',
      whereArgs: [
        now.toIso8601String(),
        futureDate.toIso8601String(),
      ],
      orderBy: 'expiryDate ASC',
    );
    
    return result.map((map) => Product.fromMap(map)).toList();
  }

  // Update product
  Future<int> updateProduct(Product product) async {
    final db = await database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // Delete product
  Future<int> deleteProduct(String id) async {
    final db = await database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete expired products
  Future<int> deleteExpiredProducts() async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    return await db.delete(
      'products',
      where: 'expiryDate < ?',
      whereArgs: [now],
    );
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  // ============ FOOD DONATIONS METHODS ============
  
  // Insert food donation
  Future<String> insertFoodDonation(FoodDonation donation) async {
    final db = await database;
    final id = donation.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final donationWithId = donation.copyWith(id: id);
    
    await db.insert(
      'food_donations',
      donationWithId.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    
    return id;
  }

  // Get all food donations
  Future<List<FoodDonation>> getAllFoodDonations() async {
    final db = await database;
    final result = await db.query(
      'food_donations',
      orderBy: 'createdAt DESC',
    );
    
    return result.map((map) => FoodDonation.fromMap(map)).toList();
  }

  // Get user's food donations
  Future<List<FoodDonation>> getUserFoodDonations(String userId) async {
    final db = await database;
    final result = await db.query(
      'food_donations',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    
    return result.map((map) => FoodDonation.fromMap(map)).toList();
  }

  // Update food donation
  Future<int> updateFoodDonation(FoodDonation donation) async {
    final db = await database;
    return db.update(
      'food_donations',
      donation.toMap(),
      where: 'id = ?',
      whereArgs: [donation.id],
    );
  }

  // Delete food donation
  Future<int> deleteFoodDonation(String id) async {
    final db = await database;
    return await db.delete(
      'food_donations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============ NGO METHODS ============
  
  // Get all NGOs
  Future<List<NGO>> getAllNGOs() async {
    final db = await database;
    final result = await db.query('ngos');
    
    return result.map((map) => NGO.fromMap(map)).toList();
  }

  // Get NGO by ID
  Future<NGO?> getNGO(String id) async {
    final db = await database;
    final maps = await db.query(
      'ngos',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return NGO.fromMap(maps.first);
  }

  // Insert NGO
  Future<String> insertNGO(NGO ngo) async {
    final db = await database;
    await db.insert(
      'ngos',
      ngo.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return ngo.id;
  }

  // Public method to insert sample NGOs
  Future<void> insertSampleNGOsPublic() async {
    final db = await database;
    await _insertSampleNGOs(db);
  }
}

