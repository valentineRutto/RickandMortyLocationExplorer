import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/async_status.dart';
import '../../data/location_repository.dart';
import '../../models/location.dart';

class LocationListController extends ChangeNotifier {
  LocationListController(this._repository);

  final LocationRepository _repository;
  final List<Location> locations = [];

  AsyncStatus status = AsyncStatus.initial;
  bool isRefreshing = false;
  bool isLoadingMore = false;
  bool hasNextPage = false;
  int _page = 1;
  String nameQuery = '';
  String typeQuery = '';
  String? errorMessage;
  DateTime? lastUpdated;
  Timer? _debounce;

  Future<void> start() async {
    final cached = _repository.readCachedLocations();
    if (cached != null) {
      locations
        ..clear()
        ..addAll(cached.page.results);
      hasNextPage = cached.page.info.next != null;
      lastUpdated = cached.lastUpdated;
      status = locations.isEmpty ? AsyncStatus.empty : AsyncStatus.success;
      notifyListeners();
      unawaited(refresh(silent: true));
      return;
    }

    await refresh();
  }

  Future<void> refresh({bool silent = false}) async {
    _page = 1;
    errorMessage = null;
    if (silent && locations.isNotEmpty) {
      isRefreshing = true;
    } else {
      status = AsyncStatus.loading;
    }
    notifyListeners();

    try {
      final result = await _repository.fetchLocations(
        page: _page,
        name: nameQuery,
        type: typeQuery,
        cacheResult: nameQuery.trim().isEmpty && typeQuery.trim().isEmpty,
      );
      locations
        ..clear()
        ..addAll(result.page.results);
      hasNextPage = result.page.info.next != null;
      lastUpdated = result.lastUpdated;
      status = locations.isEmpty ? AsyncStatus.empty : AsyncStatus.success;
    } on Object catch (error) {
      errorMessage = error.toString();
      if (locations.isEmpty) status = AsyncStatus.error;
    } finally {
      isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasNextPage || status != AsyncStatus.success) return;

    isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _page + 1;
      final result = await _repository.fetchLocations(
        page: nextPage,
        name: nameQuery,
        type: typeQuery,
        cacheResult: false,
      );
      _page = nextPage;
      locations.addAll(result.page.results);
      hasNextPage = result.page.info.next != null;
    } on Object catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  void setNameQuery(String value) {
    nameQuery = value;
    _scheduleFilterRefresh();
  }

  void setTypeQuery(String value) {
    typeQuery = value;
    _scheduleFilterRefresh();
  }

  void clearFilters() {
    nameQuery = '';
    typeQuery = '';
    _debounce?.cancel();
    unawaited(refresh());
  }

  void _scheduleFilterRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), refresh);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
