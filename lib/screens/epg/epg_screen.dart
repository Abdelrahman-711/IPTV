import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/iptv_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/epg.dart';
import '../../models/channel.dart';
import '../../models/watch_history.dart';
import '../../utils/constants.dart';
import '../../widgets/loading_indicator.dart';
import '../player/player_screen.dart';

class EpgScreen extends StatefulWidget {
  const EpgScreen({super.key});

  @override
  State<EpgScreen> createState() => _EpgScreenState();
}

class _EpgScreenState extends State<EpgScreen> {
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _verticalController = ScrollController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEpg();
  }

  Future<void> _loadEpg() async {
    setState(() => _isLoading = true);
    await context.read<IptvProvider>().loadEpg(force: true);
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('TV Guide'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: _selectDate,
            tooltip: 'Select Date',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEpg,
            tooltip: 'Refresh EPG',
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Loading TV Guide...')
          : _buildEpgGrid(),
    );
  }

  Widget _buildEpgGrid() {
    final provider = context.watch<IptvProvider>();
    final channels = provider.allChannels;

    if (channels.isEmpty) {
      return const EmptyState(
        icon: Icons.grid_view,
        title: 'No EPG data available',
        subtitle: 'Try refreshing or check your connection',
      );
    }

    return Column(
      children: [
        _buildDateSelector(),
        _buildTimeHeader(),
        Expanded(
          child: ListView.builder(
            controller: _verticalController,
            itemCount: channels.length,
            itemBuilder: (context, index) {
              return _buildChannelRow(channels[index], provider);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return Container(
      height: 40,
      color: AppColors.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemBuilder: (context, index) {
          final date = DateTime.now().add(Duration(days: index));
          final isSelected = _selectedDate.day == date.day &&
              _selectedDate.month == date.month;

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                index == 0
                    ? 'Today'
                    : index == 1
                        ? 'Tomorrow'
                        : '${date.month}/${date.day}',
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeHeader() {
    return Container(
      height: 30,
      color: AppColors.surface,
      child: Row(
        children: [
          const SizedBox(
            width: AppConstants.epgChannelLabelWidth,
            child: Center(
              child: Text(
                'Channel',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _horizontalController,
              scrollDirection: Axis.horizontal,
              itemCount: 24,
              itemBuilder: (context, index) {
                return SizedBox(
                  width: AppConstants.epgHourWidth / 2,
                  child: Text(
                    '${index.toString().padLeft(2, '0')}:00',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelRow(Channel channel, IptvProvider provider) {
    final programs = provider.epgService?.getPrograms(
      channel.epgChannelId,
      date: _selectedDate,
    ) ?? [];

    return Container(
      height: AppConstants.epgChannelHeight,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _playChannel(channel),
            child: Container(
              width: AppConstants.epgChannelLabelWidth,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              color: AppColors.surface,
              child: Row(
                children: [
                  if (channel.streamIcon.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        channel.streamIcon,
                        width: 28,
                        height: 28,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.live_tv,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  else
                    const Icon(Icons.live_tv, size: 20, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      channel.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: programs.isEmpty
                ? Container(
                    color: AppColors.card,
                    child: const Center(
                      child: Text(
                        'No program data',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: programs.map((p) => _buildProgramTile(p, channel)).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgramTile(EpgProgram program, Channel channel) {
    final durationMinutes = program.duration.inMinutes;
    final width = (durationMinutes / 60) * AppConstants.epgHourWidth;

    Color bgColor;
    if (program.isCurrentlyAiring) {
      bgColor = AppColors.epgCurrent;
    } else if (program.isPast) {
      bgColor = AppColors.epgPast;
    } else {
      bgColor = AppColors.card;
    }

    return GestureDetector(
      onTap: () => _showProgramDetails(program, channel),
      child: Container(
        width: width.clamp(60, double.infinity),
        height: AppConstants.epgChannelHeight - 4,
        margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(4),
          border: program.isCurrentlyAiring
              ? Border.all(color: AppColors.primary, width: 1)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              program.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: program.isCurrentlyAiring ? AppColors.primary : AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              program.formattedTime,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 9),
            ),
            if (program.isCurrentlyAiring)
              LinearProgressIndicator(
                value: program.progress,
                backgroundColor: AppColors.divider,
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                minHeight: 2,
              ),
          ],
        ),
      ),
    );
  }

  void _showProgramDetails(EpgProgram program, Channel channel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                program.title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${channel.name} | ${program.formattedTime}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              if (program.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  program.description,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.4),
                ),
              ],
              if (program.isCurrentlyAiring) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _playChannel(channel);
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Watch Now'),
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 7)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _playChannel(Channel channel) {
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
