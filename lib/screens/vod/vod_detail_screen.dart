import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/iptv_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/vod.dart';
import '../../models/watch_history.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../player/player_screen.dart';

class VodDetailScreen extends StatefulWidget {
  final VodStream vod;

  const VodDetailScreen({super.key, required this.vod});

  @override
  State<VodDetailScreen> createState() => _VodDetailScreenState();
}

class _VodDetailScreenState extends State<VodDetailScreen> {
  VodInfo? _vodInfo;
  bool _isLoading = true;
  bool _isFavorite = false;
  WatchHistoryItem? _historyItem;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<IptvProvider>();
    try {
      final info = await provider.getVodInfo(widget.vod.streamId);
      final isFav = await provider.isFavorite(widget.vod.streamId.toString(), 'vod');
      final history = await provider.getHistoryItem(widget.vod.streamId.toString(), 'vod');
      if (mounted) {
        setState(() {
          _vodInfo = info;
          _isFavorite = isFav;
          _historyItem = history;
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
          SliverToBoxAdapter(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (widget.vod.streamIcon.isNotEmpty)
              CachedNetworkImage(
                imageUrl: widget.vod.streamIcon,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.card,
                  child: const Icon(Icons.movie, size: 64, color: AppColors.textMuted),
                ),
              )
            else
              Container(
                color: AppColors.card,
                child: const Icon(Icons.movie, size: 64, color: AppColors.textMuted),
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
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.vod.name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          _buildMetadata(),
          const SizedBox(height: 16),
          _buildActionButtons(),
          const SizedBox(height: 16),
          if (_vodInfo != null) _buildInfoSection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMetadata() {
    final info = _vodInfo;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        if (widget.vod.rating > 0)
          _buildTag(
            Icons.star,
            widget.vod.rating.toStringAsFixed(1),
            getRatingColor(widget.vod.rating),
          ),
        if (info?.genre.isNotEmpty ?? false) _buildTag(Icons.category, info!.genre, AppColors.textMuted),
        if (info?.duration.isNotEmpty ?? false) _buildTag(Icons.access_time, info!.duration, AppColors.textMuted),
        if (info?.releaseDate.isNotEmpty ?? false) _buildTag(Icons.calendar_today, info!.releaseDate, AppColors.textMuted),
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

  Widget _buildActionButtons() {
    final bool canResume = _historyItem?.canResume ?? false;

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _playMovie(resume: false),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Play'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        if (canResume) ...[
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _playMovie(resume: true),
              icon: const Icon(Icons.replay, color: AppColors.textPrimary),
              label: const Text('Resume', style: TextStyle(color: AppColors.textPrimary)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.divider),
              ),
            ),
          ),
        ],
        const SizedBox(width: 12),
        IconButton(
          onPressed: _toggleFavorite,
          icon: Icon(
            _isFavorite ? Icons.favorite : Icons.favorite_border,
            color: _isFavorite ? AppColors.primary : AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_vodInfo!.plot.isNotEmpty) ...[
          const Text(
            'Plot',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _vodInfo!.plot,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_vodInfo!.cast.isNotEmpty) ...[
          const Text('Cast', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(_vodInfo!.cast, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
        ],
        if (_vodInfo!.director.isNotEmpty) ...[
          const Text('Director', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(_vodInfo!.director, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ],
    );
  }

  void _toggleFavorite() {
    final provider = context.read<IptvProvider>();
    provider.toggleFavorite(
      contentId: widget.vod.streamId.toString(),
      contentType: 'vod',
      title: widget.vod.name,
      posterUrl: widget.vod.streamIcon,
      categoryName: widget.vod.categoryName,
    );
    setState(() => _isFavorite = !_isFavorite);
  }

  void _playMovie({bool resume = false}) {
    final auth = context.read<AuthProvider>();
    final streamUrl = widget.vod.getStreamUrl(
      auth.serverUrl,
      auth.username,
      auth.password,
    );

    final provider = context.read<IptvProvider>();
    provider.addToHistory(WatchHistoryItem(
      contentId: widget.vod.streamId.toString(),
      contentType: 'vod',
      title: widget.vod.name,
      posterUrl: widget.vod.streamIcon,
      streamUrl: streamUrl,
      categoryName: widget.vod.categoryName,
    ));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: widget.vod.name,
          streamUrl: streamUrl,
          contentId: widget.vod.streamId.toString(),
          contentType: 'vod',
          posterUrl: widget.vod.streamIcon,
          startPosition: resume && _historyItem != null
              ? Duration(seconds: _historyItem!.progressSeconds.toInt())
              : null,
        ),
      ),
    );
  }
}
