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

  static Future<int> updatePassword(String id, String hashedPassword) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {'password': hashedPassword},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> updateRole(String id, int roleId) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {'roleId': roleId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> delete(String id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('member', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Member>> getMembers() async {
    return searchMembers();
  }

  static Future<List<Member>> searchMembers({
    String? keyword,
    String? roleName,
  }) async {
    Database db = await DbHelper.instance.database;
    final List<String> conditions = [];
    final List<Object?> args = [];

    if (roleName != null && roleName.isNotEmpty && roleName != 'all') {
      conditions.add('role.name = ?');
      args.add(roleName);
    }
    if (keyword != null && keyword.trim().isNotEmpty) {
      final String kw = '%${keyword.trim()}%';
      conditions.add(
        '(member.email LIKE ? OR member.givenName LIKE ? OR member.surname LIKE ? OR COALESCE(member.companyName, \'\') LIKE ?)',
      );
      args.addAll([kw, kw, kw, kw]);
    }

    final String whereClause =
        conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';
    final String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id $whereClause ORDER BY member.createdAt DESC";
    List<Map<String, Object?>> data = await db.rawQuery(sql, args);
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
