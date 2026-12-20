import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _database;

  // Opens (or creates) goals.db and creates the goals table.
  static Future<void> initDatabase() async {
    final databasesPath = await getDatabasesPath();

    _database = await openDatabase(
      join(databasesPath, 'goals.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE goals('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'subject TEXT, '
          'hours INTEGER, '
          'done INTEGER)',
        );
      },
    );
  }

  // Saves a goal and returns its new id.
  static Future<int> insertGoal(Map<String, dynamic> goal) async {
    return await _database!.insert('goals', {
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': goal['done'] ? 1 : 0,
    });
  }

  // Returns all saved goals as a list of maps.
  static Future<List<Map<String, dynamic>>> getGoals() async {
    final rows = await _database!.query('goals');

    return rows.map((row) {
      return {
        'id': row['id'],
        'subject': row['subject'],
        'hours': (row['hours'] as num).round(),
        'done': row['done'] == 1,
      };
    }).toList();
  }

  // Changes the done value of one goal.
  static Future<void> updateGoal(int id, bool done) async {
    await _database!.update(
      'goals',
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Removes one goal.
  static Future<void> deleteGoal(int id) async {
    await _database!.delete(
      'goals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
