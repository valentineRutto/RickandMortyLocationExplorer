import 'location.dart';

class LocationPage {
  const LocationPage({required this.info, required this.results});

  final PageInfo info;
  final List<Location> results;

  factory LocationPage.fromJson(Map<String, dynamic> json) {
    return LocationPage(
      info: PageInfo.fromJson(json['info'] as Map<String, dynamic>? ?? {}),
      results:
          (json['results'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(Location.fromJson)
              .toList() ??
          const [],
    );
  }

  factory LocationPage.empty({required int page}) {
    return LocationPage(
      info: PageInfo(count: 0, pages: page, next: null, previous: null),
      results: const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'info': info.toJson(),
      'results': results.map((location) => location.toJson()).toList(),
    };
  }
}

class PageInfo {
  const PageInfo({
    required this.count,
    required this.pages,
    required this.next,
    required this.previous,
  });

  final int count;
  final int pages;
  final String? next;
  final String? previous;

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      count: json['count'] as int? ?? 0,
      pages: json['pages'] as int? ?? 0,
      next: json['next'] as String?,
      previous: json['prev'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'count': count, 'pages': pages, 'next': next, 'prev': previous};
  }
}
