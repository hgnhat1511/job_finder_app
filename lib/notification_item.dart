class AppNotification {
  final int? id;
  final String recipientId;
  final String title;
  final String message;
  final String type;
  final int? relatedJobId;
  final int? relatedApplicationId;
  final String? targetRoute;
  final bool isRead;
  final String? createdAt;

  AppNotification({
    this.id,
    required this.recipientId,
    required this.title,
    required this.message,
    required this.type,
    this.relatedJobId,
    this.relatedApplicationId,
    this.targetRoute,
    this.isRead = false,
    this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as int?,
      recipientId: map['recipientId'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      type: map['type'] as String,
      relatedJobId: map['relatedJobId'] as int?,
      relatedApplicationId: map['relatedApplicationId'] as int?,
      targetRoute: map['targetRoute'] as String?,
      isRead: ((map['isRead'] as num?)?.toInt() ?? 0) == 1,
      createdAt: map['createdAt'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'recipientId': recipientId,
      'title': title,
      'message': message,
      'type': type,
      'relatedJobId': relatedJobId,
      'relatedApplicationId': relatedApplicationId,
      'targetRoute': targetRoute,
      'isRead': isRead ? 1 : 0,
    };
  }
}
