import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/role.dart';

class RoleRepository {
  static Future<List<Role>> getRoles() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, dynamic>> data = await db.query('role', orderBy: 'id ASC');
    return data.map(Role.fromMap).toList();
  }

  static Future<Role?> getRoleByName(String name) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, dynamic>> data = await db.query(
      'role',
      where: 'name = ?',
      whereArgs: [name],
    );
    if (data.isNotEmpty) {
      return Role.fromMap(data.first);
    }
    return null;
  }
}
