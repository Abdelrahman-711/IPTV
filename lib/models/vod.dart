class VodStream {
  final int streamId;
  final String name;
  final String streamIcon;
  final double rating;
  final String rating5based;
  final String added;
  final int categoryId;
  final String categoryName;
  final String containerExtension;
  final String customSid;
  final String directSource;
  final VodInfo? info;

  VodStream({
    required this.streamId,
    required this.name,
    this.streamIcon = '',
    this.rating = 0.0,
    this.rating5based = '',
    this.added = '',
    required this.categoryId,
    this.categoryName = '',
    this.containerExtension = 'mp4',
    this.customSid = '',
    this.directSource = '',
    this.info,
  });

  factory VodStream.fromJson(Map<String, dynamic> json) {
    return VodStream(
      streamId: _parseInt(json['stream_id']),
      name: (json['name'] as String?) ?? '',
      streamIcon: (json['stream_icon'] as String?) ?? '',
      rating: _parseDouble(json['rating']),
      rating5based: (json['rating_5based']?.toString()) ?? '',
      added: (json['added']?.toString()) ?? '',
      categoryId: _parseInt(json['category_id']),
      categoryName: (json['category_name'] as String?) ?? '',
      containerExtension: (json['container_extension'] as String?) ?? 'mp4',
      customSid: (json['custom_sid'] as String?) ?? '',
      directSource: (json['direct_source'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stream_id': streamId,
      'name': name,
      'stream_icon': streamIcon,
      'rating': rating,
      'rating_5based': rating5based,
      'added': added,
      'category_id': categoryId,
      'category_name': categoryName,
      'container_extension': containerExtension,
      'custom_sid': customSid,
      'direct_source': directSource,
    };
  }

  String getStreamUrl(String serverUrl, String username, String password) {
    return '$serverUrl/movie/$username/$password/$streamId.$containerExtension';
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class VodInfo {
  final String plot;
  final String cast;
  final String director;
  final String genre;
  final String releaseDate;
  final String duration;
  final String durationSecs;
  final String backdrop;
  final String youtubeTrailer;
  final String tmdbId;

  VodInfo({
    this.plot = '',
    this.cast = '',
    this.director = '',
    this.genre = '',
    this.releaseDate = '',
    this.duration = '',
    this.durationSecs = '',
    this.backdrop = '',
    this.youtubeTrailer = '',
    this.tmdbId = '',
  });

  factory VodInfo.fromJson(Map<String, dynamic> json) {
    final info = json['info'] as Map<String, dynamic>? ?? json;
    return VodInfo(
      plot: (info['plot'] as String?) ?? '',
      cast: (info['cast'] as String?) ?? '',
      director: (info['director'] as String?) ?? '',
      genre: (info['genre'] as String?) ?? '',
      releaseDate: (info['releasedate'] as String?) ?? (info['release_date'] as String?) ?? '',
      duration: (info['duration'] as String?) ?? '',
      durationSecs: (info['duration_secs']?.toString()) ?? '',
      backdrop: _parseBackdrop(info['backdrop_path']),
      youtubeTrailer: (info['youtube_trailer'] as String?) ?? '',
      tmdbId: (info['tmdb_id']?.toString()) ?? '',
    );
  }

  static String _parseBackdrop(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is List && value.isNotEmpty) return value.first.toString();
    return '';
  }
}
