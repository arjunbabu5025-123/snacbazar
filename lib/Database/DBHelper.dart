import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../Constant/ConstantString.dart';
import '../HRMS/Backend/Model/SavedJobModel.dart';
import '../Model/Dynamic/Category.dart';
import '../Model/Dynamic/User.dart';

class DBHelper {
  DBHelper._();
  static final DBHelper getInstance = DBHelper._();

  static const String _tableCategories = "business_category";

  // Column names
  static const String _colId = "id";
  static const String _colName = "category_name";
  static const String _colImage = "category_image";
  static const String _colParent = "parent_category";
  static const String _colHaveChild = "have_child";
  static const String _colSearchText = "search_text";
  static const String _colMetaDesc = "Meta_Description";
  static const String _colTitle = "Title";
  static const String _colAlt = "alt";
  static const String _colCreatedAt = "created_at";

  static const String _jobSavedTable = "job_saved";

  static const String _jobId = "job_id";
  static const String _jobTitle = "job_title";
  static const String _jobCompany = "company_name";
  static const String _jobSalary = "salary";
  static const String _jobAddress = "location";
  static const String _jobExperience = "experience";
  static const String _jobVacancy = "vacancy";
  static const String _jobCreatedAt = "created_at";

  Database? _db;

  Future<Database> getDB() async {
    _db ??= await _openDB();
    return _db!;
  }

  // 📂 Open or Create the database
  Future<Database> _openDB() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final String dbPath = join(dir.path, "SrankBazaar.db");

    return await openDatabase(
      dbPath, // ✅ first argument must be path
      version: dbVersion, // ⬅️ increment version to trigger onUpgrade
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE $_tableCategories (
          $_colId TEXT,
          $_colName TEXT,
          $_colImage TEXT,
          $_colParent TEXT,
          $_colHaveChild TEXT,
          $_colSearchText TEXT,
          $_colMetaDesc TEXT,
          $_colTitle TEXT,
          $_colAlt TEXT,
          $_colCreatedAt TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');

        await db.execute('''
        CREATE TABLE $_jobSavedTable (
          $_jobId TEXT PRIMARY KEY,
          $_jobTitle TEXT,
          $_jobCompany TEXT,
          $_jobSalary TEXT,
          $_jobAddress TEXT,
          $_jobExperience TEXT,
          $_jobVacancy TEXT,
          $_jobCreatedAt TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');

        await _createUserDetailsTable(db);
        await _createPendingPaymentsTable(db);
        await _createApiCacheTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 6) {
          try {
            await db.execute(
                "ALTER TABLE $_tableUserDetails ADD COLUMN email_verified_at TEXT;");
            print("✅ email_verified_at column added successfully");
          } catch (e) {
            print("⚠️ Column might already exist or failed to add: $e");
          }
        }
        if (oldVersion < 7) {
          await _createPendingPaymentsTable(db);
        }
        if (oldVersion < 8) {
          await _createApiCacheTable(db);
        }
      },
    );
  }

  // ➕ Insert new category
  Future<bool> addCategory(Category category) async {
    final db = await getDB();

    final int rowsInserted = await db.insert(
      _tableCategories,
      {
        _colId: category.id,
        _colName: category.categoryName,
        _colImage: category.categoryImage,
        _colParent: category.parentCategory,
        _colHaveChild: category.haveChild,
        _colSearchText: category.searchText,
        _colMetaDesc: category.metaDescription,
        _colTitle: category.title,
        _colAlt: category.alt,
        _colCreatedAt: DateTime.now().toIso8601String(),
      },
    );

    return rowsInserted > 0;
  }

  Future<List<Category>> getCategoryList() async {
    final db = await getDB();
    final List<Map<String, dynamic>> maps = await db.query(
      _tableCategories,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  Future<bool> updateCreatedAt(String id) async {
    final db = await getDB();
    int updatedCount = await db.update(
      _tableCategories,
      {
        'created_at': DateTime.now().toIso8601String(),
      },
      where: '$_colId = ?',
      whereArgs: [id],
    );

    return updatedCount > 0;
  }

  Future<void> deleteOldestCategory() async {
    final db = await getDB();

    // Find the oldest row by created_at
    final List<Map<String, dynamic>> oldestRow = await db.query(
      _tableCategories,
      orderBy: 'created_at ASC',
      limit: 1,
    );

    if (oldestRow.isNotEmpty) {
      final String id = oldestRow.first[_colId].toString();

      // Delete the row using its ID
      await db.delete(
        _tableCategories,
        where: '$_colId = ?',
        whereArgs: [id],
      );
    } else {
      print("ℹ️ No data found to delete.");
    }
  }

  Future<void> clearCategoryTable() async {
    final db = await getDB();
    await db.delete(_tableCategories); // Deletes all rows
  }

  // 📋 Show all tables
  Future<void> showAllTables() async {
    final db = await getDB();
    final List<Map<String, dynamic>> tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';");

    // ignore: unused_local_variable
    for (var table in tables) {
      // print("➡️ ${table['name']}");
    }
    // print("📊 Total Tables: ${tables.length}");
  }

  Future<bool> addJobSaved(SaveJobModel job) async {
    final db = await getDB();
    final int rowsInserted = await db.insert(
      _jobSavedTable,
      {
        _jobId: job.jobId,
        _jobTitle: job.jobTitle,
        _jobCompany: job.jobCompany,
        _jobSalary: job.jobSalary,
        _jobAddress: job.jobAddress,
        _jobExperience: job.jobExperience,
        _jobVacancy: job.jobVacancy,
        _jobCreatedAt: DateTime.now().toIso8601String(),
      },
    );

    return rowsInserted > 0;
  }

  Future<List<SaveJobModel>> jobSavedList() async {
    final db = await getDB();
    final List<Map<String, dynamic>> maps = await db.query(
      _jobSavedTable,
      orderBy: '$_jobCreatedAt DESC',
    );
    return maps.map((map) => SaveJobModel.fromMap(map)).toList();
  }

  Future<void> deleteJobById(String jobId) async {
    final db = await getDB();
    await db.delete(
      _jobSavedTable,
      where: '$_jobId = ?',
      whereArgs: [jobId],
    );
  }

  Future<void> clearDatabaseOnLogout() async {
    try {
      final Directory dir = await getApplicationDocumentsDirectory();
      final String dbPath = join(dir.path, "SrankBazaar.db");

      // Check if DB exists
      if (await File(dbPath).exists()) {
        await deleteDatabase(dbPath);
        _db = null; // reset reference
        print("🗑️ Database deleted successfully on logout.");
      } else {
        print("ℹ️ Database file not found.");
      }
    } catch (e) {
      print("❌ Error deleting database: $e");
    }
  }

//   User Details Table

//   User Details Table

  static const String _tableUserDetails = "user_details";

  Future<void> _createUserDetailsTable(Database db) async {
    await db.execute('''
  CREATE TABLE $_tableUserDetails (
    id TEXT PRIMARY KEY,
    srank_id TEXT,
    name TEXT,
    mobile TEXT,
    email TEXT,
    password TEXT,
    user_type TEXT,
    bussiness_owner TEXT,
    active_status TEXT,
    approved TEXT,
    mobile_otp TEXT,
    email_otp TEXT,
    email_verified_at TEXT,            -- ✅ newly added column
    signup_address TEXT,
    register_date TEXT,
    refer_code TEXT,
    refer_points TEXT,
    address TEXT,
    occupation TEXT,
    resume TEXT,
    gender TEXT,
    dob TEXT,
    marital_status TEXT,
    fcm TEXT,
    profile_picture TEXT,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
  )
''');
  }

  /// Insert / Update user
  Future<bool> addUserDetails(User user) async {
    final db = await getDB();
    final int rowsInserted = await db.insert(
      _tableUserDetails,
      {
        "id": user.id,
        "srank_id": user.srankId,
        "name": user.name,
        "mobile": user.mobile,
        "email": user.email,
        "password": user.password,
        "user_type": user.userType,
        "bussiness_owner": user.bussinessOwner,
        "active_status": user.activeStatus,
        "approved": user.approved,
        "mobile_otp": user.mobileOtp,
        "email_otp": user.emailOtp,
        "email_verified_at": user.emailVerifiedAt, // ✅ added new field
        "signup_address": user.signupAddress,
        "register_date": user.registerDate,
        "refer_code": user.referCode,
        "refer_points": user.referPoints,
        "address": user.address,
        "occupation": user.occupation,
        "resume": user.resume,
        "gender": user.gender,
        "dob": user.dob,
        "marital_status": user.maritalStatus,
        "fcm": user.fcm,
        "profile_picture": user.profilePicture,
        "created_at": DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace, // update if same id
    );
    return rowsInserted > 0;
  }

  /// Get single user (if exists)
  Future<User?> getUserDetails() async {
    final db = await getDB();
    final List<Map<String, dynamic>> maps = await db.query(
      _tableUserDetails,
      limit: 1,
    );

    if (maps.isNotEmpty) {
      final data = maps.first;
      return User(
        id: data["id"] ?? "",
        srankId: data["srank_id"] ?? "",
        name: data["name"] ?? "",
        mobile: data["mobile"] ?? "",
        email: data["email"] ?? "",
        password: data["password"] ?? "",
        userType: data["user_type"] ?? "",
        bussinessOwner: data["bussiness_owner"] ?? "",
        activeStatus: data["active_status"] ?? "",
        approved: data["approved"] ?? "",
        mobileOtp: data["mobile_otp"] ?? "",
        emailOtp: data["email_otp"] ?? "",
        emailVerifiedAt: data["email_verified_at"] ?? "", // ✅ newly added
        signupAddress: data["signup_address"] ?? "",
        registerDate: data["register_date"] ?? "",
        referCode: data["refer_code"] ?? "",
        referPoints: data["refer_points"] ?? "",
        address: data["address"] ?? "",
        occupation: data["occupation"] ?? "",
        resume: data["resume"] ?? "",
        gender: data["gender"] ?? "",
        dob: data["dob"] ?? "",
        maritalStatus: data["marital_status"] ?? "",
        fcm: data["fcm"] ?? "",
        profilePicture: data["profile_picture"] ?? "",
      );
    }
    return null;
  }

  /// Clear user table
  Future<void> clearUserDetails() async {
    final db = await getDB();
    await db.delete(_tableUserDetails);
  }

  // ============================
  // Pending Payments Table (Process-Death Recovery)
  // ============================
  static const String _tablePendingPayments = "pending_payments";

  Future<void> _createPendingPaymentsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tablePendingPayments (
        local_key TEXT PRIMARY KEY,
        payment_type TEXT NOT NULL,
        order_id TEXT,
        draft_token TEXT,
        business_id TEXT,
        adset_id TEXT,
        user_id TEXT,
        payer_name TEXT,
        amount TEXT,
        currency TEXT,
        razorpay_key TEXT,
        payment_id TEXT,
        signature TEXT,
        status TEXT NOT NULL,
        failure_reason TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> upsertPendingPayment(Map<String, dynamic> payment) async {
    final db = await getDB();
    await _createPendingPaymentsTable(db);
    await db.insert(
      _tablePendingPayments,
      payment,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getPendingPaymentByKey(String localKey) async {
    final db = await getDB();
    await _createPendingPaymentsTable(db);
    final rows = await db.query(
      _tablePendingPayments,
      where: 'local_key = ?',
      whereArgs: [localKey],
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first : null;
  }

  Future<Map<String, dynamic>?> getLatestPendingPaymentByDraftToken(
    String draftToken,
  ) async {
    if (draftToken.isEmpty) return null;
    final db = await getDB();
    await _createPendingPaymentsTable(db);
    final rows = await db.query(
      _tablePendingPayments,
      where: 'payment_type = ? AND draft_token = ?',
      whereArgs: ['business_listing', draftToken],
      orderBy: 'updated_at DESC',
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first : null;
  }

  Future<List<Map<String, dynamic>>> getActivePendingPayments() async {
    final db = await getDB();
    await _createPendingPaymentsTable(db);
    return await db.query(
      _tablePendingPayments,
      where: "status IN ('pending', 'verifying', 'pending_verification')",
      orderBy: 'updated_at DESC',
    );
  }

  Future<void> updatePendingPaymentStatus(
    String localKey, {
    required String status,
    String? orderId,
    String? paymentId,
    String? signature,
    String? failureReason,
  }) async {
    final db = await getDB();
    await _createPendingPaymentsTable(db);
    final updates = <String, dynamic>{
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (orderId != null) updates['order_id'] = orderId;
    if (paymentId != null) updates['payment_id'] = paymentId;
    if (signature != null) updates['signature'] = signature;
    if (failureReason != null) updates['failure_reason'] = failureReason;

    await db.update(
      _tablePendingPayments,
      updates,
      where: 'local_key = ?',
      whereArgs: [localKey],
    );
  }

  Future<void> deletePendingPayment(String localKey) async {
    final db = await getDB();
    await _createPendingPaymentsTable(db);
    await db.delete(
      _tablePendingPayments,
      where: 'local_key = ?',
      whereArgs: [localKey],
    );
  }

  // ============================
  // Master Data API Cache Table (TTL Caching)
  // ============================
  static const String _tableApiCache = "api_cache";

  Future<void> _createApiCacheTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tableApiCache (
        cache_key TEXT PRIMARY KEY,
        payload TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> saveApiCache(String cacheKey, String payload) async {
    try {
      final db = await getDB();
      await _createApiCacheTable(db);
      await db.insert(
        _tableApiCache,
        {
          'cache_key': cacheKey,
          'payload': payload,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  Future<String?> getApiCache(
    String cacheKey, {
    required Duration maxAge,
  }) async {
    try {
      final db = await getDB();
      await _createApiCacheTable(db);
      final rows = await db.query(
        _tableApiCache,
        where: 'cache_key = ?',
        whereArgs: [cacheKey],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final updatedAtMs = rows.first['updated_at'] as int? ?? 0;
      final ageMs = DateTime.now().millisecondsSinceEpoch - updatedAtMs;
      if (ageMs < 0 || ageMs > maxAge.inMilliseconds) {
        return null;
      }
      return rows.first['payload'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearApiCache([String? cacheKey]) async {
    try {
      final db = await getDB();
      await _createApiCacheTable(db);
      if (cacheKey != null) {
        await db.delete(
          _tableApiCache,
          where: 'cache_key = ?',
          whereArgs: [cacheKey],
        );
      } else {
        await db.delete(_tableApiCache);
      }
    } catch (_) {}
  }
}
