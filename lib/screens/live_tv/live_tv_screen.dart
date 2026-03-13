import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/iptv_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/channel.dart';
import '../../models/watch_history.dart';
import '../../utils/constants.dart';
import '../../widgets/category_chips.dart';
import '../../widgets/channel_tile.dart';
import '../../widgets/loading_indicator.dart';
import '../player/player_screen.dart';
import '../epg/epg_screen.dart';

class LiveTvScreen extends StatefulWidget {
  const LiveTvScreen({super.key});

  @override
  State<LiveTvScreen> createState() => _LiveTvScreenState();
}

class _LiveTvScreenState extends State<LiveTvScreen> {
  final _searchController = TextEditingController();
  String _localFilter = '';
  final Map<String, bool> _favoriteCache = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Live TV'),
        actions: [
          IconButton(
            icon: const Icon(Icons.grid_view),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EpgScreen()),
              );
            },
            tooltip: 'TV Guide',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final provider = context.read<IptvProvider>();
              provider.loadLiveCategories();
              provider.loadLiveStreams();
            },
          ),
        ],
      ),
      body: Consumer<IptvProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              _buildSearchBar(),
              const SizedBox(height: 8),
              CategoryChips(
                categories: provider.liveCategories,
                selectedCategoryId: provider.selectedLiveCategoryId,
                onCategorySelected: provider.selectLiveCategory,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: provider.isLoadingLive
                    ? const ShimmerList()
                    : _buildChannelList(provider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search channels...',
          prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
          suffixIcon: _localFilter.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textMuted),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _localFilter = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
        onChanged: (value) {
          setState(() => _localFilter = value.toLowerCase());
        },
      ),
    );
  }

  Widget _buildChannelList(IptvProvider provider) {
    var channels = provider.channels;

    if (_localFilter.isNotEmpty) {
      channels = channels
          .where((c) => c.name.toLowerCase().contains(_localFilter))
          .toList();
    }

    if (channels.isEmpty) {
      return const EmptyState(
        icon: Icons.live_tv,
        title: 'No channels found',
        subtitle: 'Try changing the category or search filter',
      );
    }

    return ListView.builder(
      itemCount: channels.length,
      itemBuilder: (context, index) {
        final channel = channels[index];
        return FutureBuilder<bool>(
          future: _isFavorite(provider, channel),
          builder: (context, snapshot) {
            return ChannelTile(
              channel: channel,
              isFavorite: snapshot.data ?? false,
              currentProgram: _getCurrentProgram(provider, channel),
              onTap: () => _playChannel(context, channel),
              onFavoriteTap: () => _toggleFavorite(provider, channel),
            );
          },
        );
      },
    );
  }

  String? _getCurrentProgram(IptvProvider provider, Channel channel) {
    if (provider.epgService == null) return null;
    final program = provider.epgService!.getCurrentProgram(channel.epgChannelId);
    return program?.title;
  }

  Future<bool> _isFavorite(IptvProvider provider, Channel channel) async {
    final key = 'live_${channel.streamId}';
    if (_favoriteCache.containsKey(key)) return _favoriteCache[key]!;
    final result = await provider.isFavorite(channel.streamId.toString(), 'live');
    _favoriteCache[key] = result;
    return result;
  }

  void _toggleFavorite(IptvProvider provider, Channel channel) {
    _favoriteCache.remove('live_${channel.streamId}');
    provider.toggleFavorite(
      contentId: channel.streamId.toString(),
      contentType: 'live',
      title: channel.name,
      posterUrl: channel.streamIcon,
      categoryName: channel.categoryName,
    );
    setState(() {});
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
