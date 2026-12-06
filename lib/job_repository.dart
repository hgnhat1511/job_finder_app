import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/job.dart';

class JobRepository {
  static const String _baseSelect = """
    SELECT job.*,
           subCategory.name AS subCategoryName,
           category.id AS categoryId,
           category.name AS categoryName,
           jobStatus.name AS statusName,
           (SELECT COUNT(*) FROM application WHERE application.jobId = job.id) AS applicantCount
    FROM job
    JOIN subCategory ON job.subCategoryId = subCategory.id
    JOIN category ON subCategory.categoryId = category.id
    JOIN jobStatus ON job.statusId = jobStatus.id
  """;

  static Future<List<Job>> getApprovedJobs() async {
    return searchApprovedJobs();
  }

  static Future<List<Job>> searchApprovedJobs({
    String? keyword,
    int? categoryId,
    List<int>? subCategoryIds,
    String? location,
    String? jobType,
    double? minSalary,
    String sortBy = 'newest',
  }) async {
    Database db = await DbHelper.instance.database;
    final List<String> conditions = ['job.statusId = ?'];
    final List<Object?> args = [2];

    if (keyword != null && keyword.trim().isNotEmpty) {
      final String kw = '%${keyword.trim()}%';
      conditions.add(
        '(job.title LIKE ? OR job.companyName LIKE ? OR job.location LIKE ? OR subCategory.name LIKE ?)',
      );
      args.addAll([kw, kw, kw, kw]);
    }
    if (subCategoryIds != null && subCategoryIds.isNotEmpty) {
      final String placeholders =
          List.filled(subCategoryIds.length, '?').join(', ');
      conditions.add('job.subCategoryId IN ($placeholders)');
      args.addAll(subCategoryIds);
    } else if (categoryId != null) {
      conditions.add('subCategory.categoryId = ?');
      args.add(categoryId);
    }
    if (location != null && location.trim().isNotEmpty && location != 'Tất cả') {
      conditions.add('job.location = ?');
      args.add(location);
    }
    if (jobType != null && jobType.trim().isNotEmpty && jobType != 'Tất cả') {
      conditions.add('job.jobType = ?');
      args.add(jobType);
    }
    if (minSalary != null && minSalary > 0) {
      conditions.add('job.salaryMax >= ?');
      args.add(minSalary);
    }

    final String orderBy;
    switch (sortBy) {
      case 'salary_desc':
        orderBy = 'job.salaryMax DESC, job.salaryMin DESC, job.id DESC';
        break;
      case 'salary_asc':
        orderBy = 'job.salaryMin ASC, job.salaryMax ASC, job.id DESC';
        break;
      case 'deadline_asc':
        orderBy = 'job.deadline ASC, job.id DESC';
        break;
      default:
        orderBy = 'job.id DESC';
    }

    final String sql =
        '$_baseSelect WHERE ${conditions.join(' AND ')} ORDER BY $orderBy';
    List<Map<String, Object?>> data = await db.rawQuery(sql, args);
    return data.map(Job.fromMap).toList();
  }

  static Future<List<Job>> getJobsByEmployer(String employerId) async {
    Database db = await DbHelper.instance.database;
    String sql = '$_baseSelect WHERE job.employerId = ? ORDER BY job.id DESC';
    List<Map<String, Object?>> data = await db.rawQuery(sql, [employerId]);
    return data.map(Job.fromMap).toList();
  }

  static Future<List<Job>> getAllJobs({int? statusId, String? keyword}) async {
    Database db = await DbHelper.instance.database;
    final List<String> conditions = [];
    final List<Object?> args = [];

    if (statusId != null) {
      conditions.add('job.statusId = ?');
      args.add(statusId);
    }
    if (keyword != null && keyword.trim().isNotEmpty) {
      final String kw = '%${keyword.trim()}%';
      conditions.add('(job.title LIKE ? OR job.companyName LIKE ?)');
      args.addAll([kw, kw]);
    }

    String whereClause =
        conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';
    String sql = '$_baseSelect $whereClause ORDER BY job.statusId ASC, job.id DESC';
    List<Map<String, Object?>> data = await db.rawQuery(sql, args);
    return data.map(Job.fromMap).toList();
  }

  static Future<List<Job>> getRelatedJobs(Job job) async {
    Database db = await DbHelper.instance.database;
    String sql =
        '$_baseSelect WHERE job.subCategoryId = ? AND job.id != ? AND job.statusId = ? ORDER BY job.id DESC';
    List<Map<String, Object?>> data =
        await db.rawQuery(sql, [job.subCategoryId, job.id, 2]);
    return data.map(Job.fromMap).toList();
  }

  static Future<Job?> getJob(int id) async {
    Database db = await DbHelper.instance.database;
    String sql = '$_baseSelect WHERE job.id = ?';
    List<Map<String, Object?>> data = await db.rawQuery(sql, [id]);
    if (data.isNotEmpty) {
      return Job.fromMap(data.first);
    }
    return null;
  }

  static Future<List<String>> getDistinctLocations() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.rawQuery(
      'SELECT DISTINCT location FROM job WHERE statusId = ? ORDER BY location ASC',
      [2],
    );
    return data.map((row) => row['location'] as String).toList();
  }

  static Future<int> add(Job obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('job', obj.toMap());
  }

  static Future<int> update(Job obj) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'job',
      obj.toMap(),
      where: 'id = ?',
      whereArgs: [obj.id],
    );
  }

  static Future<int> updateStatus(int id, int statusId) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'job',
      {'statusId': statusId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('job', where: 'id = ?', whereArgs: [id]);
  }

  static Future<Map<String, int>> getStatusStats() async {
    Database db = await DbHelper.instance.database;
    String sql =
        'SELECT jobStatus.name AS statusName, COUNT(job.id) AS total FROM jobStatus LEFT JOIN job ON job.statusId = jobStatus.id GROUP BY jobStatus.id, jobStatus.name';
    List<Map<String, Object?>> data = await db.rawQuery(sql);
    final Map<String, int> result = {};
    for (final row in data) {
      result[row['statusName'] as String] = (row['total'] as num?)?.toInt() ?? 0;
    }
    return result;
  }

  static Future<List<Map<String, Object?>>> getCategoryStats() async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT category.name AS categoryName, COUNT(job.id) AS total
      FROM category
      LEFT JOIN subCategory ON subCategory.categoryId = category.id
      LEFT JOIN job ON job.subCategoryId = subCategory.id
      GROUP BY category.id, category.name
      ORDER BY total DESC, category.id ASC
    """;
    return await db.rawQuery(sql);
  }
}
