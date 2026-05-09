import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/company_model.dart';
import '../models/project_model.dart';
import '../models/worker_model.dart';
import '../models/salary_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    // Bumped to v3 so the app automatically builds the new tables without crashing
    _database = await _initDB('solar_record_v3.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE companies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        companyId INTEGER NOT NULL,
        clientName TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL,
        installedPanels INTEGER NOT NULL,
        structurePanels INTEGER NOT NULL,
        rateWattage TEXT NOT NULL,
        ratePerWatt REAL NOT NULL,
        extraExpenses REAL NOT NULL,
        contractType TEXT NOT NULL,
        workerIds TEXT NOT NULL,
        status TEXT NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        FOREIGN KEY (companyId) REFERENCES companies (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE workers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        role TEXT NOT NULL,
        imagePath TEXT,
        baseSalary REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE salaries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workerId INTEGER NOT NULL,
        date TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        description TEXT NOT NULL,
        FOREIGN KEY (workerId) REFERENCES workers (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        companyName TEXT,
        ownerName TEXT,
        contactPhone TEXT,
        signaturePath TEXT
      )
    ''');

    // Insert a blank settings row so we can always update ID 1 safely
    await db.insert('settings', {
      'companyName': '',
      'ownerName': '',
      'contactPhone': '',
      'signaturePath': null,
    });
  }

  // ==========================================
  // --- COMPANY CRUD ---
  // ==========================================
  Future<int> createCompany(Company company) async {
    final db = await instance.database;
    return await db.insert('companies', company.toMap());
  }

  Future<List<Company>> readAllCompanies() async {
    final db = await instance.database;
    final result = await db.query('companies', orderBy: 'name ASC');
    return result.map((json) => Company.fromMap(json)).toList();
  }

  Future<int> updateCompany(Company company) async {
    final db = await instance.database;
    return await db.update(
      'companies',
      company.toMap(),
      where: 'id = ?',
      whereArgs: [company.id],
    );
  }

  Future<int> deleteCompany(int id) async {
    final db = await instance.database;
    return await db.delete('companies', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // --- PROJECT CRUD ---
  // ==========================================
  Future<int> createProject(Project project) async {
    final db = await instance.database;
    return await db.insert('projects', project.toMap());
  }

  Future<List<Project>> readProjects(int companyId) async {
    final db = await instance.database;
    final result = await db.query(
      'projects',
      where: 'companyId = ?',
      whereArgs: [companyId],
    );
    return result.map((json) => Project.fromMap(json)).toList();
  }

  Future<int> updateProject(Project project) async {
    final db = await instance.database;
    return await db.update(
      'projects',
      project.toMap(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
  }

  Future<int> deleteProject(int id) async {
    final db = await instance.database;
    return await db.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Project>> searchProjects(String query) async {
    final db = await instance.database;
    final result = await db.query(
      'projects',
      where: 'clientName LIKE ? OR location LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return result.map((json) => Project.fromMap(json)).toList();
  }

  // ==========================================
  // --- WORKER CRUD ---
  // ==========================================
  Future<int> createWorker(Worker worker) async {
    final db = await instance.database;
    return await db.insert('workers', worker.toMap());
  }

  Future<List<Worker>> readAllWorkers() async {
    final db = await instance.database;
    final result = await db.query('workers', orderBy: 'name ASC');
    return result.map((json) => Worker.fromMap(json)).toList();
  }

  Future<int> updateWorker(Worker worker) async {
    final db = await instance.database;
    return await db.update(
      'workers',
      worker.toMap(),
      where: 'id = ?',
      whereArgs: [worker.id],
    );
  }

  Future<int> deleteWorker(int id) async {
    final db = await instance.database;
    return await db.delete('workers', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // --- SALARY & TRANSACTIONS ---
  // ==========================================
  Future<int> addTransaction(SalaryTransaction txn) async {
    final db = await instance.database;
    return await db.insert('salaries', txn.toMap());
  }

  Future<List<SalaryTransaction>> getWorkerHistory(int workerId) async {
    final db = await instance.database;
    final result = await db.query(
      'salaries',
      where: 'workerId = ?',
      whereArgs: [workerId],
      orderBy: 'id DESC',
    );
    return result.map((json) => SalaryTransaction.fromMap(json)).toList();
  }

  Future<double> getTotalAdvances(int workerId) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      "SELECT SUM(amount) as total FROM salaries WHERE workerId = ? AND type = 'Advance'",
      [workerId],
    );
    if (result.isNotEmpty && result.first['total'] != null) {
      return (result.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  // ==========================================
  // --- SETTINGS ---
  // ==========================================
  Future<Map<String, dynamic>> getSettings() async {
    final db = await instance.database;
    final result = await db.query('settings', where: 'id = ?', whereArgs: [1]);
    if (result.isNotEmpty) return result.first;
    return {};
  }

  Future<int> updateSettings(Map<String, dynamic> values) async {
    final db = await instance.database;
    return await db.update('settings', values, where: 'id = ?', whereArgs: [1]);
  }

  // ==========================================
  // --- GLOBAL DASHBOARD STATS (V3) ---
  // ==========================================
  Future<Map<String, dynamic>> getGlobalStats() async {
    final db = await instance.database;
    final projects = await db.query('projects');

    int totalProjects = projects.length;
    int completed = 0;
    int ongoing = 0;
    double totalWatts = 0.0;

    for (var p in projects) {
      if (p['status'] == 'Completed') completed++;
      if (p['status'] == 'Ongoing') ongoing++;

      double watts =
          double.tryParse(
            p['rateWattage'].toString().replaceAll(RegExp(r'[^0-9.]'), ''),
          ) ??
          0;
      int panels = p['installedPanels'] as int;
      totalWatts += (panels * watts);
    }

    return {
      'totalProjects': totalProjects,
      'completed': completed,
      'ongoing': ongoing,
      'totalKW': totalWatts / 1000,
    };
  }
}
