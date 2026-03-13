import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/channel.dart';
import '../models/category.dart';
import '../models/vod.dart';
import '../models/series.dart';
import '../models/user_data.dart';

class XtreamService {
  final String serverUrl;
  final String username;
  final String password;
  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 30);

  XtreamService({
    required this.serverUrl,
    required this.username,
    required this.password,
    http.Client? client,
  }) : _client = client ?? http.Client();

  String get _baseUrl {
    String url = serverUrl.trim();
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  String get _apiUrl => '$_baseUrl/player_api.php?username=$username&password=$password';

  Uri _buildUri({String? action, Map<String, String>? extraParams}) {
    String url = _apiUrl;
    if (action != null) {
      url += '&action=$action';
    }
    if (extraParams != null) {
      extraParams.forEach((key, value) {
        url += '&$key=$value';
      });
    }
    return Uri.parse(url);
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        return {'data': decoded};
      }
      throw XtreamException(
        'Server returned status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on FormatException {
      throw XtreamException('Invalid response format from server');
    }
  }

  Future<List<dynamic>> _getList(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is List) {
          return decoded;
        }
        return [];
      }
      throw XtreamException(
        'Server returned status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on FormatException {
      throw XtreamException('Invalid response format from server');
    }
  }

  // Authentication
  Future<AuthResponse> authenticate() async {
    final uri = _buildUri();
    final data = await _getJson(uri);
    final authResponse = AuthResponse.fromJson(data);
    if (!authResponse.isAuthenticated) {
      throw XtreamException('Authentication failed. Check your credentials.');
    }
    return authResponse;
  }

  // Live TV Categories
  Future<List<Category>> getLiveCategories() async {
    final uri = _buildUri(action: 'get_live_categories');
    final data = await _getList(uri);
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) => Category.fromJson(json))
        .toList();
  }

  // Live TV Streams
  Future<List<Channel>> getLiveStreams({int? categoryId}) async {
    final extra = categoryId != null ? {'category_id': categoryId.toString()} : null;
    final uri = _buildUri(action: 'get_live_streams', extraParams: extra);
    final data = await _getList(uri);
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) => Channel.fromJson(json))
        .toList();
  }

  // VOD Categories
  Future<List<Category>> getVodCategories() async {
    final uri = _buildUri(action: 'get_vod_categories');
    final data = await _getList(uri);
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) => Category.fromJson(json))
        .toList();
  }

  // VOD Streams
  Future<List<VodStream>> getVodStreams({int? categoryId}) async {
    final extra = categoryId != null ? {'category_id': categoryId.toString()} : null;
    final uri = _buildUri(action: 'get_vod_streams', extraParams: extra);
    final data = await _getList(uri);
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) => VodStream.fromJson(json))
        .toList();
  }

  // VOD Info
  Future<VodInfo> getVodInfo(int vodId) async {
    final uri = _buildUri(
      action: 'get_vod_info',
      extraParams: {'vod_id': vodId.toString()},
    );
    final data = await _getJson(uri);
    return VodInfo.fromJson(data);
  }

  // Series Categories
  Future<List<Category>> getSeriesCategories() async {
    final uri = _buildUri(action: 'get_series_categories');
    final data = await _getList(uri);
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) => Category.fromJson(json))
        .toList();
  }

  // Series Streams
  Future<List<SeriesStream>> getSeries({int? categoryId}) async {
    final extra = categoryId != null ? {'category_id': categoryId.toString()} : null;
    final uri = _buildUri(action: 'get_series', extraParams: extra);
    final data = await _getList(uri);
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) => SeriesStream.fromJson(json))
        .toList();
  }

  // Series Info
  Future<SeriesStream> getSeriesInfo(int seriesId) async {
    final uri = _buildUri(
      action: 'get_series_info',
      extraParams: {'series_id': seriesId.toString()},
    );
    final data = await _getJson(uri);

    final seasons = <Season>[];
    if (data['seasons'] is List) {
      for (final s in (data['seasons'] as List)) {
        if (s is Map<String, dynamic>) {
          seasons.add(Season.fromJson(s));
        }
      }
    }

    final episodes = <String, List<Episode>>{};
    if (data['episodes'] is Map) {
      final epMap = data['episodes'] as Map<String, dynamic>;
      for (final entry in epMap.entries) {
        final epList = <Episode>[];
        if (entry.value is List) {
          for (final e in (entry.value as List)) {
            if (e is Map<String, dynamic>) {
              epList.add(Episode.fromJson(e));
            }
          }
        }
        episodes[entry.key] = epList;
      }
    }

    final info = data['info'] as Map<String, dynamic>? ?? {};
    return SeriesStream(
      seriesId: seriesId,
      name: (info['name'] as String?) ?? '',
      cover: (info['cover'] as String?) ?? '',
      plot: (info['plot'] as String?) ?? '',
      cast: (info['cast'] as String?) ?? '',
      director: (info['director'] as String?) ?? '',
      genre: (info['genre'] as String?) ?? '',
      releaseDate: (info['releaseDate'] as String?) ?? '',
      rating: _parseDouble(info['rating']),
      rating5based: (info['rating_5based']?.toString()) ?? '',
      backdropPath: _parseBackdrop(info['backdrop_path']),
      youtubeTrailer: (info['youtube_trailer'] as String?) ?? '',
      categoryId: _parseInt(info['category_id']),
      seasons: seasons,
      episodes: episodes,
    );
  }

  // EPG
  String getEpgUrl() {
    return '$_baseUrl/xmltv.php?username=$username&password=$password';
  }

  Future<String> getEpgXml() async {
    final uri = Uri.parse(getEpgUrl());
    final response = await _client.get(uri).timeout(const Duration(seconds: 60));
    if (response.statusCode == 200) {
      return response.body;
    }
    throw XtreamException('Failed to load EPG data');
  }

  // Short EPG
  Future<Map<String, dynamic>> getShortEpg(int streamId, {int limit = 10}) async {
    final uri = _buildUri(
      action: 'get_short_epg',
      extraParams: {
        'stream_id': streamId.toString(),
        'limit': limit.toString(),
      },
    );
    return _getJson(uri);
  }

  // Stream URLs
  String getLiveStreamUrl(int streamId, {String format = 'ts'}) {
    return '$_baseUrl/live/$username/$password/$streamId.$format';
  }

  String getVodStreamUrl(int streamId, String extension) {
    return '$_baseUrl/movie/$username/$password/$streamId.$extension';
  }

  String getSeriesStreamUrl(int episodeId, String extension) {
    return '$_baseUrl/series/$username/$password/$episodeId.$extension';
  }

  void dispose() {
    _client.close();
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _parseBackdrop(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is List && value.isNotEmpty) return value.first.toString();
    return '';
  }
}

class XtreamException implements Exception {
  final String message;
  final int? statusCode;

  XtreamException(this.message, {this.statusCode});

  @override
  String toString() => 'XtreamException: $message';
}
