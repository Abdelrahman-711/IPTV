import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/iptv_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/series.dart';
import '../../models/watch_history.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/loading_indicator.dart';
import '../player/player_screen.dart';

class SeriesDetailScreen extends StatefulWidget {
  final SeriesStream series;

  const SeriesDetailScreen({super.key, required this.series});

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  SeriesStream? _detailedSeries;
  bool _isLoading = true;
  bool _isFavorite = false;
  int _selectedSeasonIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<IptvProvider>();
    try {
      final detailed = await provider.getSeriesInfo(widget.series.seriesId);
      final isFav = await provider.isFavorite(widget.series.seriesId.toString(), 'series');
      if (mounted) {
        setState(() {
          _detailedSeries = detailed;
          _isFavorite = isFav;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(32),
                    child: LoadingIndicator(message: 'Loading series info...'),
                  )
                : _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final imageUrl = widget.series.cover.isNotEmpty
        ? widget.series.cover
        : widget.series.backdropPath;

    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.card,
                  child: const Icon(Icons.video_library, size: 64, color: AppColors.textMuted),
                ),
              )
            else
              Container(
                color: AppColors.card,
                child: const Icon(Icons.video_library, size: 64, color: AppColors.textMuted),
              ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.background],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final series = _detailedSeries ?? widget.series;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            series.name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          _buildMetadata(series),
          const SizedBox(height: 16),
          _buildFavoriteButton(),
          const SizedBox(height: 16),
          if (series.plot.isNotEmpty) ...[
            Text(
              series.plot,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_detailedSeries != null) ...[
            _buildSeasonTabs(),
            const SizedBox(height: 8),
            _buildEpisodeList(),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMetadata(SeriesStream series) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        if (series.rating > 0)
          _buildTag(
            Icons.star,
            series.rating.toStringAsFixed(1),
            getRatingColor(series.rating),
          ),
        if (series.genre.isNotEmpty) _buildTag(Icons.category, series.genre, AppColors.textMuted),
        if (series.releaseDate.isNotEmpty) _buildTag(Icons.calendar_today, series.releaseDate, AppColors.textMuted),
        if (series.cast.isNotEmpty) _buildTag(Icons.people, 'Cast: ${truncateText(series.cast, 30)}', AppColors.textMuted),
      ],
    );
  }

  Widget _buildTag(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: TextStyle(color: color, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteButton() {
    return OutlinedButton.icon(
      onPressed: _toggleFavorite,
      icon: Icon(
        _isFavorite ? Icons.favorite : Icons.favorite_border,
        color: _isFavorite ? AppColors.primary : AppColors.textPrimary,
      ),
      label: Text(
        _isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
        style: const TextStyle(color: AppColors.textPrimary),
      ),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.divider),
      ),
    );
  }

  Widget _buildSeasonTabs() {
    final seasons = _detailedSeries?.seasons ?? [];
    if (seasons.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: seasons.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final season = seasons[index];
          final isSelected = _selectedSeasonIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedSeasonIndex = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                season.name.isNotEmpty ? season.name : 'Season ${season.seasonNumber}',
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEpisodeList() {
    final seasons = _detailedSeries?.seasons ?? [];
    if (seasons.isEmpty) {
      return const EmptyState(
        icon: Icons.video_library,
        title: 'No episodes available',
      );
    }

    final selectedSeason = seasons[_selectedSeasonIndex];
    final seasonKey = selectedSeason.seasonNumber.toString();
    final episodes = _detailedSeries?.episodes[seasonKey] ?? [];

    if (episodes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: EmptyState(
          icon: Icons.video_library,
          title: 'No episodes in this season',
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: episodes.length,
      itemBuilder: (context, index) {
        final episode = episodes[index];
        return _buildEpisodeTile(episode);
      },
    );
  }

  Widget _buildEpisodeTile(Episode episode) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 100,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(6),
          ),
          child: episode.cover.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: CachedNetworkImage(
                    imageUrl: episode.cover,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const Center(
                      child: Icon(Icons.play_circle, color: AppColors.textMuted),
                    ),
                  ),
                )
              : const Center(
                  child: Icon(Icons.play_circle, color: AppColors.textMuted),
                ),
        ),
        title: Text(
          episode.title.isNotEmpty
              ? 'E${episode.episodeNum}: ${episode.title}'
              : 'Episode ${episode.episodeNum}',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (episode.duration.isNotEmpty)
              Text(
                episode.duration,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            if (episode.plot.isNotEmpty)
              Text(
                episode.plot,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
          ],
        ),
        trailing: const Icon(Icons.play_arrow, color: AppColors.primary),
        onTap: () => _playEpisode(episode),
      ),
    );
  }

  void _toggleFavorite() {
    final provider = context.read<IptvProvider>();
    provider.toggleFavorite(
      contentId: widget.series.seriesId.toString(),
      contentType: 'series',
      title: widget.series.name,
      posterUrl: widget.series.cover,
      categoryName: widget.series.categoryName,
    );
    setState(() => _isFavorite = !_isFavorite);
  }

  void _playEpisode(Episode episode) {
    final auth = context.read<AuthProvider>();
    final streamUrl = episode.getStreamUrl(
      auth.serverUrl,
      auth.username,
      auth.password,
    );

    final provider = context.read<IptvProvider>();
    provider.addToHistory(WatchHistoryItem(
      contentId: episode.id,
      contentType: 'series',
      title: '${widget.series.name} - ${episode.title.isNotEmpty ? episode.title : 'E${episode.episodeNum}'}',
      posterUrl: episode.cover.isNotEmpty ? episode.cover : widget.series.cover,
      streamUrl: streamUrl,
      categoryName: widget.series.categoryName,
    ));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: '${widget.series.name} - E${episode.episodeNum}',
          streamUrl: streamUrl,
          contentId: episode.id,
          contentType: 'series',
          posterUrl: episode.cover.isNotEmpty ? episode.cover : widget.series.cover,
        ),
      ),
    );
  }
}
