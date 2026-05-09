import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/data/rick_and_morty_api.dart';
import 'src/data/location_cache.dart';
import 'src/data/location_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final repository = LocationRepository(
    api: RickAndMortyApi(http.Client()),
    cache: LocationCache(preferences),
  );

  runApp(RickAndMortyLocationApp(repository: repository));
}
