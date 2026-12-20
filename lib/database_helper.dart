import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? database;

  // open goals.db (it is created the first time) and make the goals table
  static Future<void> initDatabase() async {
    String path = join(await getDatabasesPath(), "goals.db");

    database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE goals(id INTEGER PRIMARY KEY AUTOINCREMENT, subject TEXT, hours INTEGER, done INTEGER)",
        );
      },
    );
  }

  // save a goal and return its new id
  // sqlite has no true/false so done is saved as 1 or 0
  static Future<int> insertGoal(Map<String, dynamic> goal) async {
    int id = await database!.insert("goals", {
      "subject": goal["subject"],
      "hours": goal["hours"],
      "done": goal["done"] == true ? 1 : 0,
    });
    return id;
  }

  // get all the saved goals, done is changed back to true or false
  static Future<List<Map<String, dynamic>>> getGoals() async {
    var rows = await database!.query("goals");

    List<Map<String, dynamic>> goals = [];
    for (var row in rows) {
      goals.add({
        "id": row["id"],
        "subject": row["subject"],
        "hours": (row["hours"] as num).round(),
        "done": row["done"] == 1,
      });
    }
    return goals;
  }

  // change the done value of one goal
  static Future<void> updateGoal(int id, bool done) async {
    await database!.update(
      "goals",
      {"done": done ? 1 : 0},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // delete one goal
  static Future<void> deleteGoal(int id) async {
    await database!.delete(
      "goals",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}
