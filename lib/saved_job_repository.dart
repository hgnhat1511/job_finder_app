import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/saved_job.dart';

class SavedJobRepository {
  static Future<int> add(SavedJob obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert(
      'savedJob',
      obj.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  static Future<int> remove(String memberId, int jobId) async {
    Database db = await DbHelper.instance.database;
    return await db.delete(
      'savedJob',
      where: 'memberId = ? AND jobId = ?',
      whereArgs: [memberId, jobId],
    );
  }

  static Future<bool> isSaved(String memberId, int jobId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query(
      'savedJob',
      columns: ['id'],
      where: 'memberId = ? AND jobId = ?',
      whereArgs: [memberId, jobId],
    );
    return data.isNotEmpty;
  }

  static Future<Set<int>> getSavedJobIds(String memberId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query(
      'savedJob',
      columns: ['jobId'],
      where: 'memberId = ?',
      whereArgs: [memberId],
    );
    return data.map((row) => row['jobId'] as int).toSet();
  }

  static Future<List<SavedJob>> getByMember(String memberId) async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT savedJob.*,
             job.title AS jobTitle,
             job.companyName AS companyName,
             job.location AS location,
             job.salaryMin AS salaryMin,
             job.salaryMax AS salaryMax,
             job.jobType AS jobType,
             job.imageUrl AS imageUrl
      FROM savedJob
      JOIN job ON savedJob.jobId = job.id
      WHERE savedJob.memberId = ?
      ORDER BY savedJob.id DESC
    """;
    List<Map<String, Object?>> data = await db.rawQuery(sql, [memberId]);
    return data.map(SavedJob.fromMap).toList();
  }
}
