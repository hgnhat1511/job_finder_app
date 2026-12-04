import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/application.dart';
import 'package:job_finder_app/db_helper.dart';

class ApplicationRepository {
  static const String _baseSelect = """
    SELECT application.*,
           job.title AS jobTitle,
           job.companyName AS companyName,
           job.location AS location,
           job.imageUrl AS jobImageUrl,
           (member.surname || ' ' || member.givenName) AS candidateName,
           member.email AS candidateEmail,
           member.phone AS candidatePhone,
           member.skills AS candidateSkills,
           applicationStatus.name AS statusName
    FROM application
    JOIN job ON application.jobId = job.id
    JOIN member ON application.candidateId = member.id
    JOIN applicationStatus ON application.statusId = applicationStatus.id
  """;

  static Future<int> add(Application obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('application', obj.toMap());
  }

  static Future<bool> hasApplied(int jobId, String candidateId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query(
      'application',
      columns: ['id'],
      where: 'jobId = ? AND candidateId = ?',
      whereArgs: [jobId, candidateId],
    );
    return data.isNotEmpty;
  }

  static Future<List<Application>> getByCandidate(String candidateId) async {
    Database db = await DbHelper.instance.database;
    String sql =
        '$_baseSelect WHERE application.candidateId = ? ORDER BY application.id DESC';
    List<Map<String, Object?>> data = await db.rawQuery(sql, [candidateId]);
    return data.map(Application.fromMap).toList();
  }

  static Future<List<Application>> getByEmployer(
    String employerId, {
    int? jobId,
    int? statusId,
  }) async {
    Database db = await DbHelper.instance.database;
    final List<String> conditions = ['job.employerId = ?'];
    final List<Object?> args = [employerId];

    if (jobId != null) {
      conditions.add('application.jobId = ?');
      args.add(jobId);
    }
    if (statusId != null) {
      conditions.add('application.statusId = ?');
      args.add(statusId);
    }

    String sql =
        '$_baseSelect WHERE ${conditions.join(' AND ')} ORDER BY application.id DESC';
    List<Map<String, Object?>> data = await db.rawQuery(sql, args);
    return data.map(Application.fromMap).toList();
  }

  static Future<List<Application>> getAll({int? jobId, int? statusId}) async {
    Database db = await DbHelper.instance.database;
    final List<String> conditions = [];
    final List<Object?> args = [];

    if (jobId != null) {
      conditions.add('application.jobId = ?');
      args.add(jobId);
    }
    if (statusId != null) {
      conditions.add('application.statusId = ?');
      args.add(statusId);
    }

    String whereClause =
        conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';
    String sql = '$_baseSelect $whereClause ORDER BY application.id DESC';
    List<Map<String, Object?>> data = await db.rawQuery(sql, args);
    return data.map(Application.fromMap).toList();
  }

  static Future<int> updateStatus(
    int id,
    int statusId, {
    String? employerNote,
  }) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'application',
      {
        'statusId': statusId,
        'employerNote': employerNote,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('application', where: 'id = ?', whereArgs: [id]);
  }

  static Future<Map<String, int>> getStatusStats() async {
    Database db = await DbHelper.instance.database;
    String sql =
        'SELECT applicationStatus.name AS statusName, COUNT(application.id) AS total FROM applicationStatus LEFT JOIN application ON application.statusId = applicationStatus.id GROUP BY applicationStatus.id, applicationStatus.name';
    List<Map<String, Object?>> data = await db.rawQuery(sql);
    final Map<String, int> result = {};
    for (final row in data) {
      result[row['statusName'] as String] = (row['total'] as num?)?.toInt() ?? 0;
    }
    return result;
  }
}
