import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/job_status.dart';

class JobStatusRepository {
  static Future<List<JobStatus>> getStatuses() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data =
        await db.query('jobStatus', orderBy: 'id ASC');
    return data.map(JobStatus.fromMap).toList();
  }
}
