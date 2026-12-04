import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/sub_category.dart';

class SubCategoryRepository {
  static Future<List<SubCategory>> getSubCategories() async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT subCategory.*, category.name AS categoryName FROM subCategory JOIN category ON subCategory.categoryId = category.id ORDER BY subCategory.id ASC";
    List<Map<String, Object?>> data = await db.rawQuery(sql);
    return data.map(SubCategory.fromMap).toList();
  }

  static Future<List<SubCategory>> getSubCategoriesByCategory(int id) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT subCategory.*, category.name AS categoryName FROM subCategory JOIN category ON subCategory.categoryId = category.id WHERE subCategory.categoryId = ? ORDER BY subCategory.id ASC";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [id]);
    return data.map(SubCategory.fromMap).toList();
  }

  static Future<int> add(SubCategory obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('subCategory', obj.toMap());
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('subCategory', where: 'id = ?', whereArgs: [id]);
  }
}
