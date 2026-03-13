import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/iptv_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/channel.dart';
import '../../models/vod.dart';
import '../../models/series.dart';
import '../../models/watch_history.dart';
import '../../utils/constants.dart';
import '../../widgets/hero_banner.dart';
import '../../widgets/content_card.dart';
import '../../widgets/content_row.dart';
import '../player/player_screen.dart';
import '../vod/vod_detail_screen.dart';
import '../series/series_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<IptvProvider>(
        builder: (context, provider, _) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => provider.loadAllData(),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  backgroundColor: AppColors.background,
                  title: const Text(
                    AppConstants.appName,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
                      onPressed: () => provider.loadAllData(),
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroBanner(context, provider),
                      const SizedBox(height: 16),
                      _buildContinueWatchingRow(context, provider),
                      _buildFeaturedChannelsRow(context, provider),
                      _buildRecentMoviesRow(context, provider),
                      _buildRecentSeriesRow(context, provider),
                      _buildWatchHistoryRow(context, provider),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context, IptvProvider provider) {
    final items = <HeroBannerItem>[];

    // Add featured movies
    for (final vod in provider.allVodStreams.take(5)) {
      items.add(HeroBannerItem(
        title: vod.name,
        imageUrl: vod.streamIcon,
        category: 'Movie',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => VodDetailScreen(vod: vod)),
        ),
      ));
    }

    // Add featured channels if no movies
    if (items.isEmpty) {
      for (final channel in provider.allChannels.take(5)) {
        items.add(HeroBannerItem(
          title: channel.name,
          imageUrl: channel.streamIcon,
          category: 'Live',
          onTap: () => _playChannel(context, channel),
        ));
      }
    }

    if (items.isEmpty) return const SizedBox.shrink();
    return HeroBanner(items: items);
  }

  Widget _buildContinueWatchingRow(BuildContext context, IptvProvider provider) {
    if (provider.continueWatching.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ContentRow(
        title: 'Continue Watching',
        children: provider.continueWatching.take(20).map((item) {
          return ContentCard(
            title: item.title,
            imageUrl: item.posterUrl,
            progress: item.progressPercent,
            width: 160,
            height: 90,
            onTap: () => _resumePlayback(context, item),
          );
        }).toList(),
        height: 140,
      ),
    );
  }

  Widget _buildFeaturedChannelsRow(BuildContext context, IptvProvider provider) {
    if (provider.allChannels.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ContentRow(
        title: 'Live Channels',
        children: provider.allChannels.take(20).map((channel) {
          return ContentCard(
            title: channel.name,
            imageUrl: channel.streamIcon,
            width: 120,
            height: 120,
            onTap: () => _playChannel(context, channel),
          );
        }).toList(),
        height: 170,
      ),
    );
  }

  Widget _buildRecentMoviesRow(BuildContext context, IptvProvider provider) {
    if (provider.allVodStreams.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ContentRow(
        title: 'Movies',
        children: provider.allVodStreams.take(20).map((vod) {
          return ContentCard(
            title: vod.name,
            imageUrl: vod.streamIcon,
            subtitle: vod.rating > 0 ? '${vod.rating.toStringAsFixed(1)}/10' : null,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => VodDetailScreen(vod: vod)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRecentSeriesRow(BuildContext context, IptvProvider provider) {
    if (provider.allSeries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ContentRow(
        title: 'Series',
        children: provider.allSeries.take(20).map((series) {
          return ContentCard(
            title: series.name,
            imageUrl: series.cover,
            subtitle: series.rating > 0 ? '${series.rating.toStringAsFixed(1)}/10' : null,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SeriesDetailScreen(series: series)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWatchHistoryRow(BuildContext context, IptvProvider provider) {
    if (provider.watchHistory.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ContentRow(
        title: 'Recently Watched',
        children: provider.watchHistory.take(20).map((item) {
          return ContentCard(
            title: item.title,
            imageUrl: item.posterUrl,
            width: 140,
            height: 200,
            onTap: () => _resumePlayback(context, item),
          );
        }).toList(),
      ),
    );
  }

  void _playChannel(BuildContext context, Channel channel) {
    final auth = context.read<AuthProvider>();
    final streamUrl = channel.getHlsStreamUrl(
      auth.serverUrl,
      auth.username,
      auth.password,
    );

    final provider = context.read<IptvProvider>();
    provider.addToHistory(WatchHistoryItem(
      contentId: channel.streamId.toString(),
      contentType: 'live',
      title: channel.name,
      posterUrl: channel.streamIcon,
      streamUrl: streamUrl,
      categoryName: channel.categoryName,
    ));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: channel.name,
          streamUrl: streamUrl,
          contentId: channel.streamId.toString(),
          contentType: 'live',
          posterUrl: channel.streamIcon,
        ),
      ),
    );
  }

  void _resumePlayback(BuildContext context, WatchHistoryItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: item.title,
          streamUrl: item.streamUrl,
          contentId: item.contentId,
          contentType: item.contentType,
          posterUrl: item.posterUrl,
          startPosition: Duration(seconds: item.progressSeconds.toInt()),
        ),
      ),
    );
  }
}
