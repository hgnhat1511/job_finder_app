import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/category.dart';
import 'package:job_finder_app/db_helper.dart';

class CategoryRepository {
  static Future<List<Category>> getCategories() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data =
        await db.query('category', orderBy: 'id ASC');
    return data.map(Category.fromMap).toList();
  }

  static Future<int> add(Category obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('category', obj.toMap());
  }

  static Future<int> update(Category obj) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'category',
      obj.toMap(),
      where: 'id = ?',
      whereArgs: [obj.id],
    );
  }

  static Future<int> countJobs(int categoryId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.rawQuery(
      '''
      SELECT COUNT(job.id) AS total
      FROM job
      JOIN subCategory ON job.subCategoryId = subCategory.id
      WHERE subCategory.categoryId = ?
      ''',
      [categoryId],
    );
    return (data.first['total'] as num?)?.toInt() ?? 0;
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('category', where: 'id = ?', whereArgs: [id]);
  }
}
