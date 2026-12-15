import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  MyApp({super.key});

  @override
  State<MyApp> createState() {
    return _MyApp();
  }
}

class _MyApp extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: StudentPage());
  }
}

class StudentPage extends StatefulWidget {
  StudentPage({super.key});

  @override
  State<StudentPage> createState() {
    return _StudentPage();
  }
}

class _StudentPage extends State<StudentPage> {
  final controller = TextEditingController();

  late Future<Database> database;

  List<Map<String, Object?>> students = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    database = openMyDatabase();
    loadStudents();
  }

  // SELECT
  Future<void> loadStudents() async {
    final db = await database;
    final data = await db.query('students');

    if (!mounted) return;

    setState(() {
      students = data;
      loading = false;
    });
  }

  // INSERT
  Future<void> addStudents() async {
    final name = controller.text.trim();

    if (name.isEmpty) return;

    final db = await database;

    await db.insert('students', {'name': name});

    controller.clear();
    await loadStudents();
  }

  // UPDATE
  Future<void> updateStudent(int id, String oldName) async {
    String newName = oldName;

    final result = await showDialog<String>(
      context: this.context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit Student'),
          content: TextFormField(
            initialValue: oldName,
            onChanged: (value) {
              newName = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, newName.trim());
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );

    if (result == null || result.isEmpty) return;

    final db = await database;

    await db.update(
      'students',
      {'name': result},
      where: 'id = ?',
      whereArgs: [id],
    );

    await loadStudents();
  }

  // DELETE
  Future<void> deleteStudents(int id) async {
    final db = await database;

    await db.delete('students', where: 'id = ?', whereArgs: [id]);

    await loadStudents();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // USER INTERFACE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Students SQLite'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: 'Student Name',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 12),

            Row(
              children: [
                ElevatedButton(onPressed: addStudents, child: Text('ADD')),

                SizedBox(width: 12),

                ElevatedButton(
                  onPressed: controller.clear,
                  child: Text('CLEAR'),
                ),
              ],
            ),

            SizedBox(height: 20),

            Expanded(
              child: loading
                  ? Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            DataColumn(label: Text('ID')),
                            DataColumn(label: Text('Name')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: students.map((student) {
                            final id = student['id'] as int;
                            final name = student['name'] as String;

                            return DataRow(
                              cells: [
                                DataCell(Text('$id')),

                                DataCell(Text(name)),

                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: () {
                                          updateStudent(id, name);
                                        },
                                        icon: Icon(Icons.edit),
                                      ),

                                      IconButton(
                                        onPressed: () {
                                          deleteStudents(id);
                                        },
                                        icon: Icon(Icons.delete),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// SQLITE DATABASE
Future<Database> openMyDatabase() async {
  final folder = await getDatabasesPath();

  final path = p.join(folder, 'students_practice_v2.db');

  return await openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.execute(
        'CREATE TABLE students('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'name TEXT NOT NULL'
        ')',
      );
    },
  );
}
