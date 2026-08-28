/// Standardized pagination request parameters to prevent unbounded Firestore reads.
class PaginationParams {
  final int limit;
  final String? cursor;

  const PaginationParams({
    this.limit = 20,
    this.cursor,
  }) : assert(limit > 0 && limit <= 50, 'Pagination limit must be between 1 and 50');

  Map<String, dynamic> toJson() => {
        'limit': limit,
        if (cursor != null) 'cursor': cursor,
      };
}

/// Standardized paginated result container with pagination metadata.
class PaginatedResult<T> {
  final List<T> items;
  final bool hasMore;
  final String? nextCursor;
  final int? totalCount;

  const PaginatedResult({
    required this.items,
    required this.hasMore,
    this.nextCursor,
    this.totalCount,
  });

  factory PaginatedResult.empty() => const PaginatedResult(
        items: [],
        hasMore: false,
        nextCursor: null,
        totalCount: 0,
      );

  factory PaginatedResult.fromList({
    required List<T> allItems,
    required PaginationParams params,
    required String Function(T item) cursorExtractor,
  }) {
    int startIndex = 0;
    if (params.cursor != null) {
      final foundIndex = allItems.indexWhere((item) => cursorExtractor(item) == params.cursor);
      if (foundIndex != -1) {
        startIndex = foundIndex + 1;
      }
    }

    final sliced = allItems.skip(startIndex).take(params.limit).toList();
    final hasMore = startIndex + params.limit < allItems.length;
    final nextCursor = sliced.isNotEmpty && hasMore ? cursorExtractor(sliced.last) : null;

    return PaginatedResult(
      items: sliced,
      hasMore: hasMore,
      nextCursor: nextCursor,
      totalCount: allItems.length,
    );
  }
}
