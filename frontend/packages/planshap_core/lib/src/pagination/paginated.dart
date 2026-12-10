import 'package:dio/dio.dart' show CancelToken;

import '../network/api_client.dart';

/// Pagination limit / offset, miroir de core/pagination.py.
class PageRequest {
  const PageRequest({this.limit = defaultLimit, this.offset = 0});

  static const defaultLimit = 20;
  static const maxLimit = 100;

  final int limit;
  final int offset;

  Map<String, Object?> toQuery() => {'limit': limit, 'offset': offset};
}

/// Réponse paginée : {items, total, limit, offset, has_more}.
///
/// Nommée Paginated (et non Page) pour ne pas entrer en conflit avec `Page` de Flutter.
class Paginated<T> {
  const Paginated({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
    required this.hasMore,
  });

  factory Paginated.fromJson(
    Object? json,
    T Function(Map<String, dynamic> json) itemFromJson,
  ) {
    final map = Map<String, dynamic>.from(json! as Map);
    final rawItems = (map['items'] as List?) ?? const [];
    return Paginated(
      items: [
        for (final item in rawItems)
          itemFromJson(Map<String, dynamic>.from(item as Map)),
      ],
      total: (map['total'] as num?)?.toInt() ?? rawItems.length,
      limit: (map['limit'] as num?)?.toInt() ?? rawItems.length,
      offset: (map['offset'] as num?)?.toInt() ?? 0,
      hasMore: map['has_more'] as bool? ?? false,
    );
  }

  final List<T> items;
  final int total;
  final int limit;
  final int offset;

  /// Calculé par le backend : utilisé tel quel.
  final bool hasMore;
}

extension PaginatedRequests on ApiClient {
  /// GET paginé : `api.getPage('/events', item: Event.fromJson, query: filters.toQuery(...))`.
  Future<Paginated<T>> getPage<T>(
    String path, {
    required T Function(Map<String, dynamic> json) item,
    PageRequest page = const PageRequest(),
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) => get(
    path,
    query: {...?query, ...page.toQuery()},
    cancelToken: cancelToken,
    parse: (json) => Paginated.fromJson(json, item),
  );
}
