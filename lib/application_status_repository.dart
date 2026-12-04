import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/application_status.dart';
import 'package:job_finder_app/db_helper.dart';

class ApplicationStatusRepository {
  static Future<List<ApplicationStatus>> getStatuses() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data =
        await db.query('applicationStatus', orderBy: 'id ASC');
    return data.map(ApplicationStatus.fromMap).toList();
  }
}
