import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty_location_explorer/src/data/location_cache.dart';
import 'package:rick_and_morty_location_explorer/src/models/character.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('caches residents by url for offline detail screens', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final cache = LocationCache(preferences);

    const residentUrl = 'https://rickandmortyapi.com/api/character/1';
    const resident = Character(
      id: 1,
      name: 'Rick Sanchez',
      status: 'Alive',
      image: 'https://rickandmortyapi.com/api/character/avatar/1.jpeg',
    );

    await cache.saveResidents({residentUrl: resident});

    final cachedResidents = cache.readResidents([
      residentUrl,
      'https://rickandmortyapi.com/api/character/2',
    ]);

    expect(cachedResidents, hasLength(1));
    expect(cachedResidents.single.name, 'Rick Sanchez');
    expect(cachedResidents.single.status, 'Alive');
  });
}
