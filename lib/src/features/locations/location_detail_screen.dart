import 'package:flutter/material.dart';

import '../../core/async_status.dart';
import '../../data/location_repository.dart';
import '../../models/character.dart';
import '../../models/location.dart';
import '../../shared/empty_state.dart';
import '../../shared/error_state.dart';
import '../../shared/loading_state.dart';
import 'location_detail_controller.dart';

class LocationDetailScreen extends StatefulWidget {
  const LocationDetailScreen({
    super.key,
    required this.location,
    required this.repository,
  });

  final Location location;
  final LocationRepository repository;

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  late final LocationDetailController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LocationDetailController(
      location: widget.location,
      repository: widget.repository,
    )..loadResidents();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.location.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _LocationFields(location: widget.location),
          const SizedBox(height: 24),
          Text('Residents', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return switch (_controller.status) {
                AsyncStatus.initial || AsyncStatus.loading =>
                  const LoadingState(message: 'Loading residents'),
                AsyncStatus.empty => const EmptyState(
                  title: 'No residents listed',
                  message: 'This location does not have resident records.',
                ),
                AsyncStatus.error => ErrorState(
                  title: 'Could not load residents',
                  message: _controller.errorMessage,
                  onRetry: _controller.loadResidents,
                ),
                AsyncStatus.success => _ResidentGrid(
                  residents: _controller.residents,
                ),
              };
            },
          ),
        ],
      ),
    );
  }
}

class _LocationFields extends StatelessWidget {
  const _LocationFields({required this.location});

  final Location location;

  @override
  Widget build(BuildContext context) {
    final values = <String, String>{
      'ID': '${location.id}',
      'Name': location.name,
      'Type': location.type,
      'Dimension': location.dimension,
      'Residents': '${location.residents.length}',
      'URL': location.url,
      'Created': location.created,
    };

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: values.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  Expanded(child: Text(entry.value)),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ResidentGrid extends StatelessWidget {
  const _ResidentGrid({required this.residents});

  final List<Character> residents;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 700 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: residents.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: columns == 3 ? 1.35 : 0.82,
          ),
          itemBuilder: (context, index) {
            final resident = residents[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Image.network(
                      resident.image,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const ColoredBox(
                            color: Color(0xFFE8ECE2),
                            child: Center(child: Icon(Icons.person_outline)),
                          ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          resident.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          resident.status,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
