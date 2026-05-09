import 'package:flutter/material.dart';

import '../../core/async_status.dart';
import '../../data/location_repository.dart';
import '../../models/location.dart';
import '../../shared/empty_state.dart';
import '../../shared/error_state.dart';
import '../../shared/loading_state.dart';
import 'location_detail_screen.dart';
import 'location_list_controller.dart';

class LocationListScreen extends StatefulWidget {
  const LocationListScreen({super.key, required this.repository});

  final LocationRepository repository;

  @override
  State<LocationListScreen> createState() => _LocationListScreenState();
}

class _LocationListScreenState extends State<LocationListScreen> {
  late final LocationListController _controller;
  final _scrollController = ScrollController();
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = LocationListController(widget.repository)..start();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _typeController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    final threshold = _scrollController.position.maxScrollExtent - 320;
    if (_scrollController.position.pixels >= threshold) {
      _controller.loadMore();
    }
  }

  void _clearFilters() {
    _nameController.clear();
    _typeController.clear();
    _controller.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rick and Morty Locations')),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: _controller.refresh,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(
                    lastUpdated: _controller.lastUpdated,
                    isRefreshing: _controller.isRefreshing,
                    nameController: _nameController,
                    typeController: _typeController,
                    onNameChanged: _controller.setNameQuery,
                    onTypeChanged: _controller.setTypeQuery,
                    onClear: _clearFilters,
                  ),
                ),
                _buildBody(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    return switch (_controller.status) {
      AsyncStatus.initial || AsyncStatus.loading => const SliverFillRemaining(
        hasScrollBody: false,
        child: LoadingState(message: 'Loading locations'),
      ),
      AsyncStatus.empty => SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          title: 'No locations found',
          message: 'Try a different name or type filter.',
          actionLabel: 'Clear filters',
          onAction: _clearFilters,
        ),
      ),
      AsyncStatus.error => SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorState(
          title: 'Could not load locations',
          message: _controller.errorMessage,
          onRetry: _controller.refresh,
        ),
      ),
      AsyncStatus.success => _LocationSliverList(
        locations: _controller.locations,
        isLoadingMore: _controller.isLoadingMore,
        repository: widget.repository,
      ),
    };
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.lastUpdated,
    required this.isRefreshing,
    required this.nameController,
    required this.typeController,
    required this.onNameChanged,
    required this.onTypeChanged,
    required this.onClear,
  });

  final DateTime? lastUpdated;
  final bool isRefreshing;
  final TextEditingController nameController;
  final TextEditingController typeController;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onTypeChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 360,
                child: TextField(
                  controller: nameController,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    labelText: 'Search by name',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: onNameChanged,
                ),
              ),
              SizedBox(
                width: 240,
                child: TextField(
                  controller: typeController,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    labelText: 'Filter by type',
                    prefixIcon: Icon(Icons.filter_alt_outlined),
                  ),
                  onChanged: onTypeChanged,
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Clear filters',
                onPressed: onClear,
                icon: const Icon(Icons.clear),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatLastUpdated(lastUpdated),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              if (isRefreshing)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatLastUpdated(DateTime? value) {
    if (value == null) return 'Last updated: never';
    final local = value.toLocal();
    final date =
        '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
    final time =
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
    return 'Last updated: $date $time';
  }
}

class _LocationSliverList extends StatelessWidget {
  const _LocationSliverList({
    required this.locations,
    required this.isLoadingMore,
    required this.repository,
  });

  final List<Location> locations;
  final bool isLoadingMore;
  final LocationRepository repository;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      sliver: SliverList.separated(
        itemCount: locations.length + (isLoadingMore ? 1 : 0),
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= locations.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final location = locations[index];
          return _LocationTile(
            location: location,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LocationDetailScreen(
                    location: location,
                    repository: repository,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({required this.location, required this.onTap});

  final Location location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        title: Text(
          location.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(icon: Icons.category_outlined, label: location.type),
              _InfoChip(icon: Icons.public_outlined, label: location.dimension),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
