import 'package:flutter/foundation.dart';
import '../models/channel.dart';
import '../models/category.dart' as cat;
import '../models/vod.dart';
import '../models/series.dart';
import '../models/watch_history.dart';
import '../services/xtream_service.dart';
import '../services/database_service.dart';
import '../services/epg_service.dart';

class IptvProvider extends ChangeNotifier {
  XtreamService? _xtreamService;
  final DatabaseService _dbService;
  EpgService? _epgService;

  // Live TV
  List<cat.Category> _liveCategories = [];
  List<Channel> _allChannels = [];
  List<Channel> _filteredChannels = [];
  int? _selectedLiveCategoryId;
  bool _isLoadingLive = false;

  // VOD
  List<cat.Category> _vodCategories = [];
  List<VodStream> _allVodStreams = [];
  List<VodStream> _filteredVodStreams = [];
  int? _selectedVodCategoryId;
  bool _isLoadingVod = false;

  // Series
  List<cat.Category> _seriesCategories = [];
  List<SeriesStream> _allSeries = [];
  List<SeriesStream> _filteredSeries = [];
  int? _selectedSeriesCategoryId;
  bool _isLoadingSeries = false;

  // Favorites & History
  List<FavoriteItem> _favorites = [];
  List<WatchHistoryItem> _watchHistory = [];
  List<WatchHistoryItem> _continueWatching = [];
  bool _isLoadingFavorites = false;
  bool _isLoadingHistory = false;

  // Search
  String _searchQuery = '';
  List<Channel> _searchChannels = [];
  List<VodStream> _searchVod = [];
  List<SeriesStream> _searchSeries = [];

  // EPG
  bool _isLoadingEpg = false;

  String _error = '';

  IptvProvider({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService();

  // Getters
  List<cat.Category> get liveCategories => _liveCategories;
  List<Channel> get channels => _filteredChannels;
  List<Channel> get allChannels => _allChannels;
  int? get selectedLiveCategoryId => _selectedLiveCategoryId;
  bool get isLoadingLive => _isLoadingLive;

  List<cat.Category> get vodCategories => _vodCategories;
  List<VodStream> get vodStreams => _filteredVodStreams;
  List<VodStream> get allVodStreams => _allVodStreams;
  int? get selectedVodCategoryId => _selectedVodCategoryId;
  bool get isLoadingVod => _isLoadingVod;

  List<cat.Category> get seriesCategories => _seriesCategories;
  List<SeriesStream> get series => _filteredSeries;
  List<SeriesStream> get allSeries => _allSeries;
  int? get selectedSeriesCategoryId => _selectedSeriesCategoryId;
  bool get isLoadingSeries => _isLoadingSeries;

  List<FavoriteItem> get favorites => _favorites;
  List<WatchHistoryItem> get watchHistory => _watchHistory;
  List<WatchHistoryItem> get continueWatching => _continueWatching;
  bool get isLoadingFavorites => _isLoadingFavorites;
  bool get isLoadingHistory => _isLoadingHistory;

  List<Channel> get searchChannels => _searchChannels;
  List<VodStream> get searchVod => _searchVod;
  List<SeriesStream> get searchSeries => _searchSeries;
  String get searchQuery => _searchQuery;

  EpgService? get epgService => _epgService;
  bool get isLoadingEpg => _isLoadingEpg;

  String get error => _error;

  void setXtreamService(XtreamService service) {
    _xtreamService = service;
    _epgService = EpgService(service);
  }

  // Live TV
  Future<void> loadLiveCategories() async {
    if (_xtreamService == null) return;
    try {
      _liveCategories = await _xtreamService!.getLiveCategories();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load live categories: $e';
      notifyListeners();
    }
  }

  Future<void> loadLiveStreams() async {
    if (_xtreamService == null) return;
    _isLoadingLive = true;
    notifyListeners();

    try {
      _allChannels = await _xtreamService!.getLiveStreams();
      _applyLiveFilter();
      _isLoadingLive = false;
      notifyListeners();
    } catch (e) {
      _isLoadingLive = false;
      _error = 'Failed to load channels: $e';
      notifyListeners();
    }
  }

  void selectLiveCategory(int? categoryId) {
    _selectedLiveCategoryId = categoryId;
    _applyLiveFilter();
    notifyListeners();
  }

  void _applyLiveFilter() {
    if (_selectedLiveCategoryId == null) {
      _filteredChannels = List<Channel>.from(_allChannels);
    } else {
      _filteredChannels = _allChannels
          .where((c) => c.categoryId == _selectedLiveCategoryId)
          .toList();
    }
  }

  // VOD
  Future<void> loadVodCategories() async {
    if (_xtreamService == null) return;
    try {
      _vodCategories = await _xtreamService!.getVodCategories();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load VOD categories: $e';
      notifyListeners();
    }
  }

  Future<void> loadVodStreams() async {
    if (_xtreamService == null) return;
    _isLoadingVod = true;
    notifyListeners();

    try {
      _allVodStreams = await _xtreamService!.getVodStreams();
      _applyVodFilter();
      _isLoadingVod = false;
      notifyListeners();
    } catch (e) {
      _isLoadingVod = false;
      _error = 'Failed to load movies: $e';
      notifyListeners();
    }
  }

  void selectVodCategory(int? categoryId) {
    _selectedVodCategoryId = categoryId;
    _applyVodFilter();
    notifyListeners();
  }

  void _applyVodFilter() {
    if (_selectedVodCategoryId == null) {
      _filteredVodStreams = List<VodStream>.from(_allVodStreams);
    } else {
      _filteredVodStreams = _allVodStreams
          .where((v) => v.categoryId == _selectedVodCategoryId)
          .toList();
    }
  }

  Future<VodInfo> getVodInfo(int vodId) async {
    if (_xtreamService == null) throw Exception('Not connected');
    return _xtreamService!.getVodInfo(vodId);
  }

  // Series
  Future<void> loadSeriesCategories() async {
    if (_xtreamService == null) return;
    try {
      _seriesCategories = await _xtreamService!.getSeriesCategories();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load series categories: $e';
      notifyListeners();
    }
  }

  Future<void> loadSeries() async {
    if (_xtreamService == null) return;
    _isLoadingSeries = true;
    notifyListeners();

    try {
      _allSeries = await _xtreamService!.getSeries();
      _applySeriesFilter();
      _isLoadingSeries = false;
      notifyListeners();
    } catch (e) {
      _isLoadingSeries = false;
      _error = 'Failed to load series: $e';
      notifyListeners();
    }
  }

  void selectSeriesCategory(int? categoryId) {
    _selectedSeriesCategoryId = categoryId;
    _applySeriesFilter();
    notifyListeners();
  }

  void _applySeriesFilter() {
    if (_selectedSeriesCategoryId == null) {
      _filteredSeries = List<SeriesStream>.from(_allSeries);
    } else {
      _filteredSeries = _allSeries
          .where((s) => s.categoryId == _selectedSeriesCategoryId)
          .toList();
    }
  }

  Future<SeriesStream> getSeriesInfo(int seriesId) async {
    if (_xtreamService == null) throw Exception('Not connected');
    return _xtreamService!.getSeriesInfo(seriesId);
  }

  // EPG
  Future<void> loadEpg({bool force = false}) async {
    if (_epgService == null) return;
    _isLoadingEpg = true;
    notifyListeners();

    try {
      await _epgService!.loadEpg(force: force);
      _isLoadingEpg = false;
      notifyListeners();
    } catch (e) {
      _isLoadingEpg = false;
      _error = 'Failed to load EPG: $e';
      notifyListeners();
    }
  }

  // Search
  void search(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchChannels = [];
      _searchVod = [];
      _searchSeries = [];
      notifyListeners();
      return;
    }

    final lowerQuery = query.toLowerCase();
    _searchChannels = _allChannels
        .where((c) => c.name.toLowerCase().contains(lowerQuery))
        .take(50)
        .toList();
    _searchVod = _allVodStreams
        .where((v) => v.name.toLowerCase().contains(lowerQuery))
        .take(50)
        .toList();
    _searchSeries = _allSeries
        .where((s) => s.name.toLowerCase().contains(lowerQuery))
        .take(50)
        .toList();
    notifyListeners();
  }

  // Favorites
  Future<void> loadFavorites() async {
    _isLoadingFavorites = true;
    notifyListeners();

    try {
      _favorites = await _dbService.getFavorites();
      _isLoadingFavorites = false;
      notifyListeners();
    } catch (e) {
      _isLoadingFavorites = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite({
    required String contentId,
    required String contentType,
    required String title,
    String posterUrl = '',
    String categoryName = '',
  }) async {
    final isFav = await _dbService.isFavorite(contentId, contentType);
    if (isFav) {
      await _dbService.removeFromFavorites(contentId, contentType);
    } else {
      await _dbService.addToFavorites(FavoriteItem(
        contentId: contentId,
        contentType: contentType,
        title: title,
        posterUrl: posterUrl,
        categoryName: categoryName,
      ));
    }
    await loadFavorites();
  }

  Future<bool> isFavorite(String contentId, String contentType) async {
    return _dbService.isFavorite(contentId, contentType);
  }

  // Watch History
  Future<void> loadWatchHistory() async {
    _isLoadingHistory = true;
    notifyListeners();

    try {
      _watchHistory = await _dbService.getWatchHistory();
      _continueWatching = await _dbService.getContinueWatching();
      _isLoadingHistory = false;
      notifyListeners();
    } catch (e) {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  Future<void> addToHistory(WatchHistoryItem item) async {
    await _dbService.addToHistory(item);
    await loadWatchHistory();
  }

  Future<void> updatePlaybackProgress(
    String contentId,
    String contentType,
    double progressSeconds,
    double totalDurationSeconds,
  ) async {
    await _dbService.updateProgress(
      contentId,
      contentType,
      progressSeconds,
      totalDurationSeconds,
    );
  }

  Future<WatchHistoryItem?> getHistoryItem(String contentId, String contentType) async {
    return _dbService.getHistoryItem(contentId, contentType);
  }

  Future<void> clearHistory() async {
    await _dbService.clearHistory();
    await loadWatchHistory();
  }

  // Stream URLs
  String getLiveStreamUrl(int streamId, {String format = 'm3u8'}) {
    return _xtreamService?.getLiveStreamUrl(streamId, format: format) ?? '';
  }

  String getVodStreamUrl(int streamId, String extension) {
    return _xtreamService?.getVodStreamUrl(streamId, extension) ?? '';
  }

  String getSeriesStreamUrl(int episodeId, String extension) {
    return _xtreamService?.getSeriesStreamUrl(episodeId, extension) ?? '';
  }

  // Load all data
  Future<void> loadAllData() async {
    await Future.wait([
      loadLiveCategories(),
      loadLiveStreams(),
      loadVodCategories(),
      loadVodStreams(),
      loadSeriesCategories(),
      loadSeries(),
      loadFavorites(),
      loadWatchHistory(),
    ]);
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }
}
