import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/member.dart';

class MemberRepository {
  static Future<int> add(Member obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('member', obj.toMap());
  }

  static Future<int> update(Member obj) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {
        'givenName': obj.givenName,
        'surname': obj.surname,
        'phone': obj.phone,
        'companyName': obj.companyName,
        'headline': obj.headline,
        'skills': obj.skills,
        'bio': obj.bio,
      },
      where: 'id = ?',
      whereArgs: [obj.id],
    );
  }

  static Future<int> delete(String id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('member', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Member>> getMembers() async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id ORDER BY member.createdAt DESC";
    List<Map<String, Object?>> data = await db.rawQuery(sql);
    return data.map(Member.fromMap).toList();
  }

  static Future<Member?> getMemberByEmail(String email) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id WHERE LOWER(member.email) = LOWER(?)";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [email.trim()]);
    if (data.isNotEmpty) {
      return Member.fromMap(data.first);
    }
    return null;
  }

  static Future<Member?> getMemberById(String id) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id WHERE member.id = ?";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [id]);
    if (data.isNotEmpty) {
      return Member.fromMap(data.first);
    }
    return null;
  }

  static Future<Map<String, int>> countByRole() async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT role.name AS roleName, COUNT(member.id) AS total FROM role LEFT JOIN member ON member.roleId = role.id GROUP BY role.id, role.name";
    List<Map<String, Object?>> data = await db.rawQuery(sql);
    final Map<String, int> result = {};
    for (final row in data) {
      result[row['roleName'] as String] = (row['total'] as num?)?.toInt() ?? 0;
    }
    return result;
  }
}
