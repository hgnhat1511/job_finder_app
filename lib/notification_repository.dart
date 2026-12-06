import 'package:sqflite/sqflite.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/notification_item.dart';

class NotificationRepository {
  static Future<int> add(AppNotification obj) async {
    final Database db = await DbHelper.instance.database;
    return await db.insert('appNotification', obj.toMap());
  }

  /// Gửi thông báo cùng nội dung cho danh sách user ID không trùng lặp.
  static Future<void> notifyUsers(
    Iterable<String> recipientIds, {
    required String title,
    required String message,
    required String type,
    int? relatedJobId,
    int? relatedApplicationId,
    String? targetRoute,
  }) async {
    final Set<String> uniqueIds = recipientIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();
    for (final uid in uniqueIds) {
      await add(
        AppNotification(
          recipientId: uid,
          title: title,
          message: message,
          type: type,
          relatedJobId: relatedJobId,
          relatedApplicationId: relatedApplicationId,
          targetRoute: targetRoute,
        ),
      );
    }
  }

  /// Gửi thông báo tới tất cả tài khoản thuộc một vai trò (ví dụ: 'admin').
  static Future<void> notifyByRole(
    String roleName, {
    required String title,
    required String message,
    required String type,
    int? relatedJobId,
    int? relatedApplicationId,
    String? targetRoute,
    Iterable<String> additionalRecipientIds = const [],
  }) async {
    final members = await MemberRepository.searchMembers(roleName: roleName);
    final Set<String> recipients = {
      ...additionalRecipientIds,
      ...members.map((m) => m.id),
    };
    await notifyUsers(
      recipients,
      title: title,
      message: message,
      type: type,
      relatedJobId: relatedJobId,
      relatedApplicationId: relatedApplicationId,
      targetRoute: targetRoute,
    );
  }

  /// Gửi thông báo về Nhà tuyển dụng sở hữu tin và các tài khoản Quản trị viên.
  static Future<void> notifyEmployerAndAdmins({
    String? employerId,
    required String title,
    required String message,
    required String type,
    int? relatedJobId,
    int? relatedApplicationId,
    String targetRoute = '/employer_applications',
  }) async {
    await notifyByRole(
      'admin',
      title: title,
      message: message,
      type: type,
      relatedJobId: relatedJobId,
      relatedApplicationId: relatedApplicationId,
      targetRoute: targetRoute,
      additionalRecipientIds: [
        if (employerId != null && employerId.trim().isNotEmpty) employerId,
      ],
    );
  }

  static Future<List<AppNotification>> getByRecipient(
    String recipientId, {
    bool unreadOnly = false,
  }) async {
    final Database db = await DbHelper.instance.database;
    final String where = unreadOnly
        ? 'recipientId = ? AND isRead = 0'
        : 'recipientId = ?';
    final List<Map<String, Object?>> rows = await db.query(
      'appNotification',
      where: where,
      whereArgs: [recipientId],
      orderBy: 'id DESC',
    );
    return rows.map(AppNotification.fromMap).toList();
  }

  static Future<int> countUnread(String recipientId) async {
    final Database db = await DbHelper.instance.database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM appNotification WHERE recipientId = ? AND isRead = 0',
      [recipientId],
    );
    if (rows.isEmpty) return 0;
    return (rows.first['total'] as num?)?.toInt() ?? 0;
  }

  static Future<int> markAsRead(int id) async {
    final Database db = await DbHelper.instance.database;
    return await db.update(
      'appNotification',
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> markAllAsRead(String recipientId) async {
    final Database db = await DbHelper.instance.database;
    return await db.update(
      'appNotification',
      {'isRead': 1},
      where: 'recipientId = ? AND isRead = 0',
      whereArgs: [recipientId],
    );
  }

  static Future<int> delete(int id) async {
    final Database db = await DbHelper.instance.database;
    return await db.delete('appNotification', where: 'id = ?', whereArgs: [id]);
  }
}
