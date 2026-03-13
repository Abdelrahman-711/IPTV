class SeriesStream {
  final int seriesId;
  final String name;
  final String cover;
  final String plot;
  final String cast;
  final String director;
  final String genre;
  final String releaseDate;
  final String lastModified;
  final double rating;
  final String rating5based;
  final String backdropPath;
  final String youtubeTrailer;
  final int categoryId;
  final String categoryName;
  final List<Season> seasons;
  final Map<String, List<Episode>> episodes;

  SeriesStream({
    required this.seriesId,
    required this.name,
    this.cover = '',
    this.plot = '',
    this.cast = '',
    this.director = '',
    this.genre = '',
    this.releaseDate = '',
    this.lastModified = '',
    this.rating = 0.0,
    this.rating5based = '',
    this.backdropPath = '',
    this.youtubeTrailer = '',
    required this.categoryId,
    this.categoryName = '',
    this.seasons = const [],
    this.episodes = const {},
  });

  factory SeriesStream.fromJson(Map<String, dynamic> json) {
    return SeriesStream(
      seriesId: _parseInt(json['series_id']),
      name: (json['name'] as String?) ?? '',
      cover: (json['cover'] as String?) ?? '',
      plot: (json['plot'] as String?) ?? '',
      cast: (json['cast'] as String?) ?? '',
      director: (json['director'] as String?) ?? '',
      genre: (json['genre'] as String?) ?? '',
      releaseDate: (json['releaseDate'] as String?) ?? (json['release_date'] as String?) ?? '',
      lastModified: (json['last_modified'] as String?) ?? '',
      rating: _parseDouble(json['rating']),
      rating5based: (json['rating_5based']?.toString()) ?? '',
      backdropPath: _parseBackdrop(json['backdrop_path']),
      youtubeTrailer: (json['youtube_trailer'] as String?) ?? '',
      categoryId: _parseInt(json['category_id']),
      categoryName: (json['category_name'] as String?) ?? '',
    );
  }

  SeriesStream copyWith({
    List<Season>? seasons,
    Map<String, List<Episode>>? episodes,
  }) {
    return SeriesStream(
      seriesId: seriesId,
      name: name,
      cover: cover,
      plot: plot,
      cast: cast,
      director: director,
      genre: genre,
      releaseDate: releaseDate,
      lastModified: lastModified,
      rating: rating,
      rating5based: rating5based,
      backdropPath: backdropPath,
      youtubeTrailer: youtubeTrailer,
      categoryId: categoryId,
      categoryName: categoryName,
      seasons: seasons ?? this.seasons,
      episodes: episodes ?? this.episodes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'series_id': seriesId,
      'name': name,
      'cover': cover,
      'plot': plot,
      'cast': cast,
      'director': director,
      'genre': genre,
      'releaseDate': releaseDate,
      'last_modified': lastModified,
      'rating': rating,
      'rating_5based': rating5based,
      'backdrop_path': backdropPath,
      'youtube_trailer': youtubeTrailer,
      'category_id': categoryId,
      'category_name': categoryName,
    };
  }

  static String _parseBackdrop(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is List && value.isNotEmpty) return value.first.toString();
    return '';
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

class Season {
  final int seasonNumber;
  final String name;
  final String cover;
  final String coverBig;
  final String airDate;
  final int episodeCount;
  final String overview;

  Season({
    required this.seasonNumber,
    this.name = '',
    this.cover = '',
    this.coverBig = '',
    this.airDate = '',
    this.episodeCount = 0,
    this.overview = '',
  });

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      seasonNumber: SeriesStream._parseInt(json['season_number'] ?? json['season']),
      name: (json['name'] as String?) ?? 'Season ${json['season_number'] ?? json['season'] ?? ''}',
      cover: (json['cover'] as String?) ?? '',
      coverBig: (json['cover_big'] as String?) ?? '',
      airDate: (json['air_date'] as String?) ?? '',
      episodeCount: SeriesStream._parseInt(json['episode_count']),
      overview: (json['overview'] as String?) ?? '',
    );
  }
}

class Episode {
  final String id;
  final int episodeNum;
  final String title;
  final String containerExtension;
  final String plot;
  final String duration;
  final String durationSecs;
  final String rating;
  final String season;
  final String cover;
  final EpisodeInfo? info;

  Episode({
    required this.id,
    required this.episodeNum,
    this.title = '',
    this.containerExtension = 'mp4',
    this.plot = '',
    this.duration = '',
    this.durationSecs = '',
    this.rating = '',
    this.season = '',
    this.cover = '',
    this.info,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: (json['id']?.toString()) ?? '',
      episodeNum: SeriesStream._parseInt(json['episode_num']),
      title: (json['title'] as String?) ?? '',
      containerExtension: (json['container_extension'] as String?) ?? 'mp4',
      plot: (json['info']?['plot'] as String?) ?? (json['plot'] as String?) ?? '',
      duration: (json['info']?['duration'] as String?) ?? '',
      durationSecs: (json['info']?['duration_secs']?.toString()) ?? '',
      rating: (json['info']?['rating']?.toString()) ?? (json['rating']?.toString()) ?? '',
      season: (json['season']?.toString()) ?? '',
      cover: (json['info']?['movie_image'] as String?) ?? (json['cover'] as String?) ?? '',
      info: json['info'] != null ? EpisodeInfo.fromJson(json['info']) : null,
    );
  }

  String getStreamUrl(String serverUrl, String username, String password) {
    return '$serverUrl/series/$username/$password/$id.$containerExtension';
  }
}

class EpisodeInfo {
  final String plot;
  final String duration;
  final String durationSecs;
  final String rating;
  final String movieImage;
  final String releaseDate;
  final String bitrate;

  EpisodeInfo({
    this.plot = '',
    this.duration = '',
    this.durationSecs = '',
    this.rating = '',
    this.movieImage = '',
    this.releaseDate = '',
    this.bitrate = '',
  });

  factory EpisodeInfo.fromJson(Map<String, dynamic> json) {
    return EpisodeInfo(
      plot: (json['plot'] as String?) ?? '',
      duration: (json['duration'] as String?) ?? '',
      durationSecs: (json['duration_secs']?.toString()) ?? '',
      rating: (json['rating']?.toString()) ?? '',
      movieImage: (json['movie_image'] as String?) ?? '',
      releaseDate: (json['releasedate'] as String?) ?? '',
      bitrate: (json['bitrate']?.toString()) ?? '',
    );
  }
}
