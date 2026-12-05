class NotificationModel {
  final int id;
  final int? tenantId;
  final int? userId;
  final String type;
  final String title;
  final String message;
  final Map<String, dynamic>? data;
  final bool isRead;
  final String priority;
  final String createdAt;
  final String updatedAt;

  NotificationModel({
    required this.id,
    this.tenantId,
    this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.data,
    required this.isRead,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      tenantId: json['tenant_id'] is int ? json['tenant_id'] as int : int.tryParse(json['tenant_id']?.toString() ?? ''),
      userId: json['user_id'] is int ? json['user_id'] as int : int.tryParse(json['user_id']?.toString() ?? ''),
      type: json['type']?.toString() ?? 'general',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : null,
      isRead: json['is_read'] == true || json['is_read'] == 1,
      priority: json['priority']?.toString() ?? 'low',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }
}

class NotificationMeta {
  final int total;
  final int currentPage;

  NotificationMeta({
    required this.total,
    required this.currentPage,
  });

  factory NotificationMeta.fromJson(Map<String, dynamic> json) {
    return NotificationMeta(
      total: json['total'] ?? 0,
      currentPage: json['current_page'] ?? 1,
    );
  }
}
