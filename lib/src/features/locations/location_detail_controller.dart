import 'package:flutter/foundation.dart';

import '../../core/async_status.dart';
import '../../data/location_repository.dart';
import '../../models/character.dart';
import '../../models/location.dart';

class LocationDetailController extends ChangeNotifier {
  LocationDetailController({
    required Location location,
    required LocationRepository repository,
  }) : _location = location,
       _repository = repository;

  final Location _location;
  final LocationRepository _repository;

  AsyncStatus status = AsyncStatus.initial;
  List<Character> residents = const [];
  String? errorMessage;

  Future<void> loadResidents() async {
    if (_location.residents.isEmpty) {
      status = AsyncStatus.empty;
      notifyListeners();
      return;
    }

    status = AsyncStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      residents = await _repository.fetchResidents(_location.residents);
      status = residents.isEmpty ? AsyncStatus.empty : AsyncStatus.success;
    } on Object catch (error) {
      errorMessage = error.toString();
      status = AsyncStatus.error;
    }

    notifyListeners();
  }
}
