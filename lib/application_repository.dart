import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/application.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/notification_repository.dart';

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
    return (await getCandidateApplicationForJob(jobId, candidateId)) != null;
  }

  static Future<Application?> getCandidateApplicationForJob(
    int jobId,
    String candidateId,
  ) async {
    Database db = await DbHelper.instance.database;
    String sql =
        '$_baseSelect WHERE application.jobId = ? AND application.candidateId = ? LIMIT 1';
    List<Map<String, Object?>> data = await db.rawQuery(sql, [jobId, candidateId]);
    if (data.isNotEmpty) {
      return Application.fromMap(data.first);
    }
    return null;
  }

  static Future<int> updateCandidateResponse(
    int id,
    String responseText, {
    int? newStatusId,
  }) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'application',
      {
        'candidateResponse': responseText,
        'statusId': ?newStatusId,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Lưu phản hồi của ứng viên, chuyển trạng thái tương ứng và gửi thông báo tới NTD & Admin.
  static Future<int> respondAsCandidate(
    Application item, {
    required String responseText,
    int? newStatusId,
    required String notifType,
    required String notifTitle,
  }) async {
    if (item.id == null) return 0;
    final int ret = await updateCandidateResponse(
      item.id!,
      responseText,
      newStatusId: newStatusId,
    );
    if (ret > 0) {
      final Database db = await DbHelper.instance.database;
      final List<Map<String, Object?>> jobRows = await db.rawQuery(
        'SELECT employerId, title FROM job WHERE id = ? LIMIT 1',
        [item.jobId],
      );
      final String? employerId = jobRows.isNotEmpty
          ? jobRows.first['employerId'] as String?
          : null;
      final String jobTitle = jobRows.isNotEmpty
          ? (jobRows.first['title'] as String? ?? item.jobTitle ?? '')
          : (item.jobTitle ?? '');
      final String candidateName =
          (item.candidateName != null && item.candidateName!.trim().isNotEmpty)
              ? item.candidateName!
              : 'Ứng viên';
      final int effectiveStatus = newStatusId ?? item.statusId;
      final String statusText = Helper.applicationStatusLabel(effectiveStatus);

      await NotificationRepository.notifyEmployerAndAdmins(
        employerId: employerId,
        title: notifTitle,
        message:
            '$candidateName đã phản hồi cho vị trí "$jobTitle": $responseText (Trạng thái hiện tại: $statusText).',
        type: notifType,
        relatedJobId: item.jobId,
        relatedApplicationId: item.id,
        targetRoute: '/employer_applications',
      );
    }
    return ret;
  }

  static Future<Set<int>> getAppliedJobIds(String candidateId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query(
      'application',
      columns: ['jobId'],
      where: 'candidateId = ?',
      whereArgs: [candidateId],
    );
    return data.map((row) => row['jobId'] as int).toSet();
  }

  static Future<List<Application>> getByCandidate(
    String candidateId, {
    int? statusId,
  }) async {
    Database db = await DbHelper.instance.database;
    final List<String> conditions = ['application.candidateId = ?'];
    final List<Object?> args = [candidateId];
    if (statusId != null) {
      conditions.add('application.statusId = ?');
      args.add(statusId);
    }
    String sql =
        '$_baseSelect WHERE ${conditions.join(' AND ')} ORDER BY application.id DESC';
    List<Map<String, Object?>> data = await db.rawQuery(sql, args);
    return data.map(Application.fromMap).toList();
  }

  static Future<int> updateCandidateContent(
    int id,
    String cvSummary,
    String? coverLetter,
  ) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'application',
      {
        'cvSummary': cvSummary,
        'coverLetter': coverLetter,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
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
    bool resetCandidateResponse = false,
  }) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'application',
      {
        'statusId': statusId,
        'employerNote': employerNote,
        if (resetCandidateResponse) 'candidateResponse': null,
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
