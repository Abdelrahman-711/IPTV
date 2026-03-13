import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/iptv_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/watch_history.dart';
import '../../utils/constants.dart';
import '../../widgets/content_card.dart';
import '../../widgets/loading_indicator.dart';
import '../player/player_screen.dart';
import '../vod/vod_detail_screen.dart';
import '../series/series_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    context.read<IptvProvider>().loadFavorites();
    context.read<IptvProvider>().loadWatchHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Favorites & History'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Favorites'),
            Tab(text: 'Continue'),
            Tab(text: 'History'),
            Tab(text: 'Channels'),
          ],
        ),
      ),
      body: Consumer<IptvProvider>(
        builder: (context, provider, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildFavoritesTab(provider),
              _buildContinueWatchingTab(provider),
              _buildHistoryTab(provider),
              _buildFavoriteChannelsTab(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFavoritesTab(IptvProvider provider) {
    final favorites = provider.favorites
        .where((f) => f.contentType == 'vod' || f.contentType == 'series')
        .toList();

    if (favorites.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_border,
        title: 'No favorites yet',
        subtitle: 'Add movies and series to your favorites',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.55,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final item = favorites[index];
        return ContentCard(
          title: item.title,
          imageUrl: item.posterUrl,
          subtitle: item.categoryName.isNotEmpty ? item.categoryName : null,
          onTap: () => _onFavoriteTap(item),
        );
      },
    );
  }

  Widget _buildContinueWatchingTab(IptvProvider provider) {
    if (provider.continueWatching.isEmpty) {
      return const EmptyState(
        icon: Icons.play_circle_outline,
        title: 'Nothing to continue',
        subtitle: 'Start watching content to see it here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: provider.continueWatching.length,
      itemBuilder: (context, index) {
        final item = provider.continueWatching[index];
        return _buildHistoryTile(item, showProgress: true);
      },
    );
  }

  Widget _buildHistoryTab(IptvProvider provider) {
    if (provider.watchHistory.isEmpty) {
      return const EmptyState(
        icon: Icons.history,
        title: 'No watch history',
        subtitle: 'Your recently watched content will appear here',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _clearHistory(provider),
                icon: const Icon(Icons.delete_sweep, color: AppColors.error, size: 18),
                label: const Text('Clear All', style: TextStyle(color: AppColors.error, fontSize: 13)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: provider.watchHistory.length,
            itemBuilder: (context, index) {
              final item = provider.watchHistory[index];
              return _buildHistoryTile(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFavoriteChannelsTab(IptvProvider provider) {
    final channels = provider.favorites.where((f) => f.contentType == 'live').toList();

    if (channels.isEmpty) {
      return const EmptyState(
        icon: Icons.live_tv,
        title: 'No favorite channels',
        subtitle: 'Add channels to your favorites for quick access',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: channels.length,
      itemBuilder: (context, index) {
        final item = channels[index];
        return ListTile(
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.live_tv, color: AppColors.textMuted),
          ),
          title: Text(item.title, style: const TextStyle(color: AppColors.textPrimary)),
          subtitle: item.categoryName.isNotEmpty
              ? Text(item.categoryName, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))
              : null,
          trailing: const Icon(Icons.play_arrow, color: AppColors.primary),
          onTap: () => _playFavoriteChannel(item),
        );
      },
    );
  }

  Widget _buildHistoryTile(WatchHistoryItem item, {bool showProgress = false}) {
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: Container(
          width: 80,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (item.posterUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    item.posterUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.movie, color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                const Center(child: Icon(Icons.movie, color: AppColors.textMuted)),
              if (showProgress && item.progressPercent > 0)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    value: item.progressPercent,
                    backgroundColor: Colors.black45,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    minHeight: 3,
                  ),
                ),
            ],
          ),
        ),
        title: Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        ),
        subtitle: Text(
          '${item.contentType.toUpperCase()} ${item.categoryName.isNotEmpty ? '• ${item.categoryName}' : ''}',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
        trailing: const Icon(Icons.play_arrow, color: AppColors.primary),
        onTap: () => _resumePlayback(item),
      ),
    );
  }

  void _onFavoriteTap(FavoriteItem item) {
    final provider = context.read<IptvProvider>();

    if (item.contentType == 'vod') {
      final vod = provider.allVodStreams.where((v) => v.streamId.toString() == item.contentId).firstOrNull;
      if (vod != null) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => VodDetailScreen(vod: vod)));
      }
    } else if (item.contentType == 'series') {
      final series = provider.allSeries.where((s) => s.seriesId.toString() == item.contentId).firstOrNull;
      if (series != null) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => SeriesDetailScreen(series: series)));
      }
    }
  }

  void _playFavoriteChannel(FavoriteItem item) {
    final auth = context.read<AuthProvider>();
    final streamUrl = '${auth.serverUrl}/live/${auth.username}/${auth.password}/${item.contentId}.m3u8';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: item.title,
          streamUrl: streamUrl,
          contentId: item.contentId,
          contentType: 'live',
          posterUrl: item.posterUrl,
        ),
      ),
    );
  }

  void _resumePlayback(WatchHistoryItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: item.title,
          streamUrl: item.streamUrl,
          contentId: item.contentId,
          contentType: item.contentType,
          posterUrl: item.posterUrl,
          startPosition: item.canResume ? Duration(seconds: item.progressSeconds.toInt()) : null,
        ),
      ),
    );
  }

  Future<void> _clearHistory(IptvProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to clear all watch history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await provider.clearHistory();
    }
  }
}
