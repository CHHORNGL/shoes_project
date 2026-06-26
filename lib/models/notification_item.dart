enum NotificationType { promotion, orderUpdate, general }

class NotificationItem {
  final String id;
  final String title;
  final String subtitle;
  final String image;
  final DateTime createdAt;
  final bool isRead;
  final NotificationType type;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.createdAt,
    this.isRead = false,
    this.type = NotificationType.general,
  });

  String get timeLabel {
    final Duration difference = DateTime.now().difference(createdAt);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes} min ago';
    if (difference.inDays < 1) return '${difference.inHours} hr ago';
    return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
  }

  NotificationItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? image,
    DateTime? createdAt,
    bool? isRead,
    NotificationType? type,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      image: image ?? this.image,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'image': image,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'type': type.name,
    };
  }

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final String? rawType = json['type'] as String?;

    return NotificationItem(
      id: (json['id'] as String?) ?? '',
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      image: json['image'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      isRead: (json['isRead'] as bool?) ?? false,
      type: NotificationType.values.firstWhere(
        (value) => value.name == rawType,
        orElse: () => NotificationType.general,
      ),
    );
  }
}
