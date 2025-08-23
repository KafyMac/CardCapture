import 'dart:async';
import 'package:cardcapture/models/visiting_card_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('visiting_cards.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const textType = 'TEXT';
    const integerType = 'INTEGER PRIMARY KEY AUTOINCREMENT';

    await db.execute('''
      CREATE TABLE visiting_cards (
        id $integerType,
        name $textType,
        phone_number $textType,
        email $textType,
        company $textType,
        designation $textType,
        address $textType,
        website $textType,
        raw_text $textType NOT NULL,
        image_path $textType NOT NULL,
        created_at $textType NOT NULL
      )
    ''');
  }

  Future<int> insertVisitingCard(VisitingCardModel card) async {
    final db = await instance.database;
    return await db.insert('visiting_cards', card.toMap());
  }

  Future<List<VisitingCardModel>> getAllVisitingCards() async {
    final db = await instance.database;
    const orderBy = 'created_at DESC';
    final result = await db.query('visiting_cards', orderBy: orderBy);

    return result.map((json) => VisitingCardModel.fromMap(json)).toList();
  }

  Future<VisitingCardModel?> getVisitingCard(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'visiting_cards',
      columns: [
        'id',
        'name',
        'phone_number',
        'email',
        'company',
        'designation',
        'address',
        'website',
        'raw_text',
        'image_path',
        'created_at',
      ],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return VisitingCardModel.fromMap(maps.first);
    } else {
      return null;
    }
  }

  Future<int> updateVisitingCard(VisitingCardModel card) async {
    final db = await instance.database;
    return db.update(
      'visiting_cards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<int> deleteVisitingCard(int id) async {
    final db = await instance.database;
    return await db.delete('visiting_cards', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
