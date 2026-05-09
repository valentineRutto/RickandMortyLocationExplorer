import '../models/character.dart';
import '../models/location_page.dart';
import 'location_cache.dart';
import 'rick_and_morty_api.dart';

class LocationRepository {
  LocationRepository({
    required RickAndMortyApi api,
    required LocationCache cache,
  }) : _api = api,
       _cache = cache;

  final RickAndMortyApi _api;
  final LocationCache _cache;

  CachedLocationPage? readCachedLocations() => _cache.readLatestPage();

  Future<({LocationPage page, DateTime lastUpdated})> fetchLocations({
    required int page,
    String name = '',
    String type = '',
    bool cacheResult = true,
  }) async {
    final locationPage = await _api.fetchLocations(
      page: page,
      name: name.trim(),
      type: type.trim(),
    );
    final lastUpdated = cacheResult
        ? await _cache.saveLatestPage(locationPage)
        : DateTime.now();

    return (page: locationPage, lastUpdated: lastUpdated);
  }

  Future<List<Character>> fetchResidents(List<String> residentUrls) async {
    final urls = residentUrls.take(6).toList();

    try {
      final residents = await _api.fetchResidents(urls);
      await _cache.saveResidents({
        for (var i = 0; i < residents.length; i++) urls[i]: residents[i],
      });
      return residents;
    } on Object {
      final cachedResidents = _cache.readResidents(urls);
      if (cachedResidents.isNotEmpty) return cachedResidents;
      rethrow;
    }
  }
}
