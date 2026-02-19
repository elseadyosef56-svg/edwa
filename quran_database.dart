import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class QuranDatabase {
  static QuranDatabase? _instance;
  static QuranDatabase get instance => _instance ??= QuranDatabase._();
  QuranDatabase._();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'quran.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Create ayah table
        await db.execute('''
          CREATE TABLE ayahs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            surah_number INTEGER NOT NULL,
            ayah_number INTEGER NOT NULL,
            text TEXT NOT NULL,
            text_clean TEXT,
            page INTEGER NOT NULL,
            juz INTEGER NOT NULL,
            hizb INTEGER,
            sajda INTEGER DEFAULT 0
          )
        ''');

        // Create tafsir table
        await db.execute('''
          CREATE TABLE tafsir (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            surah_number INTEGER NOT NULL,
            ayah_number INTEGER NOT NULL,
            tafsir_text TEXT NOT NULL,
            source TEXT DEFAULT 'qalun'
          )
        ''');

        // Create bookmarks table
        await db.execute('''
          CREATE TABLE bookmarks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            surah_number INTEGER NOT NULL,
            ayah_number INTEGER NOT NULL,
            page INTEGER NOT NULL,
            note TEXT,
            created_at INTEGER NOT NULL
          )
        ''');

        // Create indexes for fast lookup
        await db.execute(
          'CREATE INDEX idx_ayahs_surah ON ayahs(surah_number, ayah_number)');
        await db.execute(
          'CREATE INDEX idx_tafsir_surah ON tafsir(surah_number, ayah_number)');
        await db.execute(
          'CREATE INDEX idx_ayahs_page ON ayahs(page)');
      },
    );
  }

  // Get ayahs by page
  Future<List<Map<String, dynamic>>> getAyahsByPage(int page) async {
    final database = await db;
    return await database.query(
      'ayahs',
      where: 'page = ?',
      whereArgs: [page],
      orderBy: 'surah_number ASC, ayah_number ASC',
    );
  }

  // Get ayahs by surah
  Future<List<Map<String, dynamic>>> getAyahsBySurah(int surahNumber) async {
    final database = await db;
    return await database.query(
      'ayahs',
      where: 'surah_number = ?',
      whereArgs: [surahNumber],
      orderBy: 'ayah_number ASC',
    );
  }

  // Get specific ayah
  Future<Map<String, dynamic>?> getAyah(
      int surahNumber, int ayahNumber) async {
    final database = await db;
    final results = await database.query(
      'ayahs',
      where: 'surah_number = ? AND ayah_number = ?',
      whereArgs: [surahNumber, ayahNumber],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  // Get tafsir
  Future<String?> getTafsir(int surahNumber, int ayahNumber) async {
    final database = await db;
    final results = await database.query(
      'tafsir',
      where: 'surah_number = ? AND ayah_number = ?',
      whereArgs: [surahNumber, ayahNumber],
      limit: 1,
    );
    return results.isNotEmpty ? results.first['tafsir_text'] as String? : null;
  }

  // Bookmarks
  Future<int> addBookmark({
    required int surahNumber,
    required int ayahNumber,
    required int page,
    String? note,
  }) async {
    final database = await db;
    return await database.insert('bookmarks', {
      'surah_number': surahNumber,
      'ayah_number': ayahNumber,
      'page': page,
      'note': note,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> getBookmarks() async {
    final database = await db;
    return await database.query(
      'bookmarks',
      orderBy: 'created_at DESC',
    );
  }

  Future<void> deleteBookmark(int id) async {
    final database = await db;
    await database.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  // Search ayahs
  Future<List<Map<String, dynamic>>> searchAyahs(String query) async {
    final database = await db;
    return await database.query(
      'ayahs',
      where: 'text_clean LIKE ?',
      whereArgs: ['%$query%'],
      limit: 50,
    );
  }

  Future<void> close() async {
    final database = await db;
    await database.close();
    _db = null;
  }
}
