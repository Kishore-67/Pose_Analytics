import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class PoseDB {
  static final PoseDB instance = PoseDB._init();

  static Database? _database;

  PoseDB._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('pose_keypoints.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final dbPath = join(documentsDirectory.path, filePath);

    return await openDatabase(dbPath, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE keypoints (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT,
        data TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT,
        image_path TEXT
      )
    ''');
  }

  Future<int> insertKeypoints(String timestamp, String data) async {
    final db = await instance.database;
    final map = {'timestamp': timestamp, 'data': data};
    return await db.insert('keypoints', map);
  }

  Future<List<Map<String, dynamic>>> fetchAllKeypoints() async {
    final db = await instance.database;
    return await db.query('keypoints');
  }

  Future<int> insertImage(File imageFile) async {
    final db = await instance.database;
    final directory = await getApplicationDocumentsDirectory();
    final fileName = basename(imageFile.path);
    final savedImagePath = join(directory.path, fileName);
    
    final savedImage = await imageFile.copy(savedImagePath);

    final map = {
      'timestamp': DateTime.now().toIso8601String(),
      'image_path': savedImage.path,
    };

    return await db.insert('images', map);
  }

  Future<List<Map<String, dynamic>>> fetchAllImages() async {
    final db = await instance.database;
    return await db.query('images');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
