import 'dart:convert';
import 'package:movie_app/model/movie.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('movies.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';

    await db.execute('''
      CREATE TABLE movie_details (
        imdbID $idType,
        title $textType,
        year $textType,
        rated $textType,
        released $textType,
        runtime $textType,
        genre $textType,
        director $textType,
        writer $textType,
        actors $textType,
        plot $textType,
        language $textType,
        country $textType,
        awards $textType,
        poster $textType,
        imdbRating $textType,
        imdbVotes $textType,
        type $textType,
        timestamp INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE search_cache (
        search_query TEXT PRIMARY KEY,
        results TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');
  }

  Future<void> insertMovieDetail(MovieDetail movie) async {
    final db = await instance.database;
    await db.insert('movie_details', {
      ...movie.toJson(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<MovieDetail?> getMovieDetail(String imdbID) async {
    final db = await instance.database;
    final maps = await db.query(
      'movie_details',
      where: 'imdbID = ?',
      whereArgs: [imdbID],
    );

    if (maps.isNotEmpty) {
      return MovieDetail.fromJson(maps.first);
    }
    return null;
  }

  Future<void> cacheSearchResults(String query, List<Movie> movies) async {
    final db = await instance.database;
    await db.insert('search_cache', {
      'search_query': query.toLowerCase(),
      'results': jsonEncode(movies.map((m) => m.toJson()).toList()),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Movie>?> getCachedSearchResults(String query) async {
    final db = await instance.database;
    final maps = await db.query(
      'search_cache',
      where: 'search_query = ?',
      whereArgs: [query.toLowerCase()],
    );

    if (maps.isNotEmpty) {
      final results = jsonDecode(maps.first['results'] as String) as List;
      return results.map((json) => Movie.fromJson(json)).toList();
    }
    return null;
  }

  Future<String?> getLastSearchQuery() async {
    final db = await instance.database;
    final maps = await db.query(
      'search_cache',
      orderBy: 'timestamp DESC',
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return maps.first['search_query'] as String;
    }
    return null;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
