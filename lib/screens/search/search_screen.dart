import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/iptv_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/channel.dart';
import '../../models/watch_history.dart';
import '../../utils/constants.dart';
import '../../widgets/content_card.dart';
import '../../widgets/loading_indicator.dart';
import '../player/player_screen.dart';
import '../vod/vod_detail_screen.dart';
import '../series/series_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: Consumer<IptvProvider>(
              builder: (context, provider, _) {
                if (provider.searchQuery.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search,
                    title: 'Search for content',
                    subtitle: 'Find live channels, movies, and series',
                  );
                }
                return _buildSearchResults(provider);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search channels, movies, series...',
          prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textMuted),
                  onPressed: () {
                    _searchController.clear();
                    context.read<IptvProvider>().search('');
                    setState(() {});
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onChanged: (value) {
          context.read<IptvProvider>().search(value);
          setState(() {});
        },
      ),
    );
  }

  Widget _buildSearchResults(IptvProvider provider) {
    final hasChannels = provider.searchChannels.isNotEmpty;
    final hasVod = provider.searchVod.isNotEmpty;
    final hasSeries = provider.searchSeries.isNotEmpty;

    if (!hasChannels && !hasVod && !hasSeries) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'No results found',
        subtitle: 'Try a different search term',
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasChannels) _buildChannelResults(provider),
          if (hasVod) _buildVodResults(provider),
          if (hasSeries) _buildSeriesResults(provider),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildChannelResults(IptvProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            'Live Channels',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.searchChannels.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final channel = provider.searchChannels[index];
              return ContentCard(
                title: channel.name,
                imageUrl: channel.streamIcon,
                width: 120,
                height: 120,
                onTap: () => _playChannel(context, channel),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVodResults(IptvProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Movies',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 260,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.searchVod.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final vod = provider.searchVod[index];
              return ContentCard(
                title: vod.name,
                imageUrl: vod.streamIcon,
                subtitle: vod.rating > 0 ? '${vod.rating.toStringAsFixed(1)}/10' : null,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => VodDetailScreen(vod: vod)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSeriesResults(IptvProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Series',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 260,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.searchSeries.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final series = provider.searchSeries[index];
              return ContentCard(
                title: series.name,
                imageUrl: series.cover,
                subtitle: series.rating > 0 ? '${series.rating.toStringAsFixed(1)}/10' : null,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SeriesDetailScreen(series: series)),
                ),
              );
            },
          ),
        ),
      ],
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
}
