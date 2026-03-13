class WatchHistoryItem {
  final int id;
  final String contentId;
  final String contentType; // 'live', 'vod', 'series'
  final String title;
  final String posterUrl;
  final double progressSeconds;
  final double totalDurationSeconds;
  final DateTime watchedAt;
  final String streamUrl;
  final String categoryName;
  final String extraData; // JSON string for extra info like season/episode

  WatchHistoryItem({
    this.id = 0,
    required this.contentId,
    required this.contentType,
    required this.title,
    this.posterUrl = '',
    this.progressSeconds = 0,
    this.totalDurationSeconds = 0,
    DateTime? watchedAt,
    this.streamUrl = '',
    this.categoryName = '',
    this.extraData = '',
  }) : watchedAt = watchedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'content_id': contentId,
      'content_type': contentType,
      'title': title,
      'poster_url': posterUrl,
      'progress_seconds': progressSeconds,
      'total_duration_seconds': totalDurationSeconds,
      'watched_at': watchedAt.toIso8601String(),
      'stream_url': streamUrl,
      'category_name': categoryName,
      'extra_data': extraData,
    };
  }

  factory WatchHistoryItem.fromMap(Map<String, dynamic> map) {
    return WatchHistoryItem(
      id: (map['id'] as int?) ?? 0,
      contentId: (map['content_id'] as String?) ?? '',
      contentType: (map['content_type'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      posterUrl: (map['poster_url'] as String?) ?? '',
      progressSeconds: _parseDouble(map['progress_seconds']),
      totalDurationSeconds: _parseDouble(map['total_duration_seconds']),
      watchedAt: DateTime.tryParse((map['watched_at'] as String?) ?? '') ?? DateTime.now(),
      streamUrl: (map['stream_url'] as String?) ?? '',
      categoryName: (map['category_name'] as String?) ?? '',
      extraData: (map['extra_data'] as String?) ?? '',
    );
  }

  double get progressPercent {
    if (totalDurationSeconds <= 0) return 0;
    return (progressSeconds / totalDurationSeconds).clamp(0.0, 1.0);
  }

  bool get canResume => progressSeconds > 10 && progressPercent < 0.95;

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class FavoriteItem {
  final int id;
  final String contentId;
  final String contentType; // 'live', 'vod', 'series'
  final String title;
  final String posterUrl;
  final DateTime addedAt;
  final String categoryName;

  FavoriteItem({
    this.id = 0,
    required this.contentId,
    required this.contentType,
    required this.title,
    this.posterUrl = '',
    DateTime? addedAt,
    this.categoryName = '',
  }) : addedAt = addedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'content_id': contentId,
      'content_type': contentType,
      'title': title,
      'poster_url': posterUrl,
      'added_at': addedAt.toIso8601String(),
      'category_name': categoryName,
    };
  }

  factory FavoriteItem.fromMap(Map<String, dynamic> map) {
    return FavoriteItem(
      id: (map['id'] as int?) ?? 0,
      contentId: (map['content_id'] as String?) ?? '',
      contentType: (map['content_type'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      posterUrl: (map['poster_url'] as String?) ?? '',
      addedAt: DateTime.tryParse((map['added_at'] as String?) ?? '') ?? DateTime.now(),
      categoryName: (map['category_name'] as String?) ?? '',
    );
  }
}
