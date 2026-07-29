/// Generic Pagination model for list endpoints.
class Pagination {
  const Pagination({
    required this.currentPage,
    required this.limit,
    required this.totalCount,
    required this.totalPages,
    required this.hasMore,
  });

  /// Factory constructor to parse standard pagination metadata.
  factory Pagination.fromJson(Map<String, dynamic> json) {
    final currentPage = json['currentPage'] as int? ?? 1;
    final limit = json['limit'] as int? ?? 10;
    final totalCount = json['totalCount'] as int? ?? 0;
    final totalPages = json['totalPages'] as int? ?? 1;
    final hasMore = json['hasMore'] as bool? ?? (currentPage < totalPages);

    return Pagination(
      currentPage: currentPage,
      limit: limit,
      totalCount: totalCount,
      totalPages: totalPages,
      hasMore: hasMore,
    );
  }

  /// Current page number.
  final int currentPage;

  /// Limit per page.
  final int limit;

  /// Total count of items available.
  final int totalCount;

  /// Total page count.
  final int totalPages;

  /// Flag indicating if there are more items to load.
  final bool hasMore;
}
