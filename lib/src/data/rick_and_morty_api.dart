import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/character.dart';
import '../models/location_page.dart';

class RickAndMortyApiException implements Exception {
  const RickAndMortyApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RickAndMortyApi {
  RickAndMortyApi(this._client);

  static final Uri _baseUri = Uri.https('rickandmortyapi.com');

  final http.Client _client;

  Future<LocationPage> fetchLocations({
    required int page,
    String name = '',
    String type = '',
  }) async {
    final query = <String, String>{'page': '$page'};
    if (name.isNotEmpty) query['name'] = name;
    if (type.isNotEmpty) query['type'] = type;

    final uri = _baseUri.replace(path: '/api/location', queryParameters: query);
    final response = await _client.get(uri);

    if (response.statusCode == 404) {
      return LocationPage.empty(page: page);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw RickAndMortyApiException(
        'Request failed with status ${response.statusCode}.',
      );
    }

    return LocationPage.fromJson(jsonDecode(response.body));
  }

  Future<List<Character>> fetchResidents(List<String> urls) async {
    if (urls.isEmpty) return const [];

    final responses = await Future.wait(
      urls.map((url) => _client.get(Uri.parse(url))),
    );

    return responses.map((response) {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw RickAndMortyApiException(
          'A resident request failed with status ${response.statusCode}.',
        );
      }
      return Character.fromJson(jsonDecode(response.body));
    }).toList();
  }
}
