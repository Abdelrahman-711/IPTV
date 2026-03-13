import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/iptv_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/category_chips.dart';
import '../../widgets/content_card.dart';
import '../../widgets/loading_indicator.dart';
import 'vod_detail_screen.dart';

class VodScreen extends StatefulWidget {
  const VodScreen({super.key});

  @override
  State<VodScreen> createState() => _VodScreenState();
}

class _VodScreenState extends State<VodScreen> {
  final _searchController = TextEditingController();
  String _localFilter = '';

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
        title: const Text('Movies'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final provider = context.read<IptvProvider>();
              provider.loadVodCategories();
              provider.loadVodStreams();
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
                categories: provider.vodCategories,
                selectedCategoryId: provider.selectedVodCategoryId,
                onCategorySelected: provider.selectVodCategory,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: provider.isLoadingVod
                    ? const ShimmerGrid()
                    : _buildGrid(provider),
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
          hintText: 'Search movies...',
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

  Widget _buildGrid(IptvProvider provider) {
    var streams = provider.vodStreams;

    if (_localFilter.isNotEmpty) {
      streams = streams
          .where((v) => v.name.toLowerCase().contains(_localFilter))
          .toList();
    }

    if (streams.isEmpty) {
      return const EmptyState(
        icon: Icons.movie,
        title: 'No movies found',
        subtitle: 'Try changing the category or search filter',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _getCrossAxisCount(context),
        childAspectRatio: 0.55,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: streams.length,
      itemBuilder: (context, index) {
        final vod = streams[index];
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
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 6;
    if (width > 900) return 5;
    if (width > 600) return 4;
    return 3;
  }
}
