import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/character.dart';
import '../models/location_page.dart';

class CachedLocationPage {
  const CachedLocationPage({required this.page, required this.lastUpdated});

  final LocationPage page;
  final DateTime lastUpdated;
}

class LocationCache {
  LocationCache(this._preferences);

  static const _pageKey = 'locations.latest_page';
  static const _updatedKey = 'locations.last_updated';
  static const _residentPrefix = 'residents.by_url.';

  final SharedPreferences _preferences;

  CachedLocationPage? readLatestPage() {
    final encodedPage = _preferences.getString(_pageKey);
    final updated = _preferences.getString(_updatedKey);
    if (encodedPage == null || updated == null) return null;

    try {
      return CachedLocationPage(
        page: LocationPage.fromJson(jsonDecode(encodedPage)),
        lastUpdated: DateTime.parse(updated),
      );
    } on Object {
      return null;
    }
  }

  Future<DateTime> saveLatestPage(LocationPage page) async {
    final now = DateTime.now();
    await _preferences.setString(_pageKey, jsonEncode(page.toJson()));
    await _preferences.setString(_updatedKey, now.toIso8601String());
    return now;
  }

  List<Character> readResidents(List<String> urls) {
    final residents = <Character>[];

    for (final url in urls) {
      final encoded = _preferences.getString('$_residentPrefix$url');
      if (encoded == null) continue;

      try {
        residents.add(Character.fromJson(jsonDecode(encoded)));
      } on Object {
        continue;
      }
    }

    return residents;
  }

  Future<void> saveResidents(Map<String, Character> residentsByUrl) async {
    for (final entry in residentsByUrl.entries) {
      await _preferences.setString(
        '$_residentPrefix${entry.key}',
        jsonEncode(entry.value.toJson()),
      );
    }
  }
}
