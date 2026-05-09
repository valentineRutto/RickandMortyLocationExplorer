import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty_location_explorer/src/data/location_cache.dart';
import 'package:rick_and_morty_location_explorer/src/data/location_repository.dart';
import 'package:rick_and_morty_location_explorer/src/features/locations/location_list_screen.dart';
import 'package:rick_and_morty_location_explorer/src/models/character.dart';
import 'package:rick_and_morty_location_explorer/src/models/location.dart';
import 'package:rick_and_morty_location_explorer/src/models/location_page.dart';

void main() {
  testWidgets('shows fetched location name, type, dimension, and timestamp', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LocationListScreen(repository: _FakeLocationRepository()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Earth (C-137)'), findsOneWidget);
    expect(find.text('Planet'), findsOneWidget);
    expect(find.text('Dimension C-137'), findsOneWidget);
    expect(find.text('Last updated: 2026-05-09 10:30'), findsOneWidget);
  });
}

class _FakeLocationRepository implements LocationRepository {
  @override
  CachedLocationPage? readCachedLocations() => null;

  @override
  Future<({LocationPage page, DateTime lastUpdated})> fetchLocations({
    required int page,
    String name = '',
    String type = '',
    bool cacheResult = true,
  }) async {
    return (
      page: const LocationPage(
        info: PageInfo(count: 1, pages: 1, next: null, previous: null),
        results: [
          Location(
            id: 1,
            name: 'Earth (C-137)',
            type: 'Planet',
            dimension: 'Dimension C-137',
            residents: [],
            url: 'https://rickandmortyapi.com/api/location/1',
            created: '2017-11-10T12:42:04.162Z',
          ),
        ],
      ),
      lastUpdated: DateTime(2026, 5, 9, 10, 30),
    );
  }

  @override
  Future<List<Character>> fetchResidents(List<String> residentUrls) async {
    return const [];
  }
}
