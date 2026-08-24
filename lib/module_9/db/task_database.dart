import 'package:m_9/module_9/model/task.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class TaskDatabase {
  static Database? db;

  static Future<Database> getDB() async {
    if (db != null) return db!;

    db = await openDatabase(
      p.join(await getDatabasesPath(), 'task.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            isDone INTEGER NOT NULL)''');
      },
    );

    return db!;
  }

  // Get all tasks
  static Future<List<Task>> getTask() async {
    final database = await getDB();

    final List<Map<String, dynamic>> maps =
    await database.query('tasks');

    return List.generate(maps.length, (i) => Task.fromMap(maps[i]),
    );
  }

  // Insert task
  static Future<void> insertTask(Task task) async {
    final database = await getDB();
    await database.insert('tasks', task.toMap());
  }

  // Delete task
  static Future<void> deleteTask(int id) async {
    final database = await getDB();
    await database.delete('tasks', where: 'id = ?', whereArgs: [id],);
  }

  // Update task
  static Future<void> updateTask(Task task) async {
    final database = await getDB();
    await database.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id],);
  }
}