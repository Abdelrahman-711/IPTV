import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/iptv_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/category_chips.dart';
import '../../widgets/content_card.dart';
import '../../widgets/loading_indicator.dart';
import 'series_detail_screen.dart';

class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key});

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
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
        title: const Text('Series'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final provider = context.read<IptvProvider>();
              provider.loadSeriesCategories();
              provider.loadSeries();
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
                categories: provider.seriesCategories,
                selectedCategoryId: provider.selectedSeriesCategoryId,
                onCategorySelected: provider.selectSeriesCategory,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: provider.isLoadingSeries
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
          hintText: 'Search series...',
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
    var seriesList = provider.series;

    if (_localFilter.isNotEmpty) {
      seriesList = seriesList
          .where((s) => s.name.toLowerCase().contains(_localFilter))
          .toList();
    }

    if (seriesList.isEmpty) {
      return const EmptyState(
        icon: Icons.video_library,
        title: 'No series found',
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
      itemCount: seriesList.length,
      itemBuilder: (context, index) {
        final series = seriesList[index];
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
