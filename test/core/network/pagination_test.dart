import 'package:flutter_test/flutter_test.dart';
import 'package:test_app/core/network/pagination.dart';

void main() {
  group('Pagination.fromJson', () {
    test('parses metadata for a paginated order list', () {
      final pagination = Pagination.fromJson({
        'currentPage': 2,
        'limit': 10,
        'totalCount': 25,
        'totalPages': 3,
        'hasMore': true,
      });

      expect(pagination.currentPage, 2);
      expect(pagination.limit, 10);
      expect(pagination.totalCount, 25);
      expect(pagination.totalPages, 3);
      expect(pagination.hasMore, isTrue);
    });

    test('uses safe defaults when metadata is absent', () {
      final pagination = Pagination.fromJson({});
      expect(pagination.currentPage, 1);
      expect(pagination.limit, 10);
      expect(pagination.totalCount, 0);
      expect(pagination.totalPages, 1);
      expect(pagination.hasMore, isFalse);
    });

    test('infers whether another page exists when hasMore is missing', () {
      expect(
        Pagination.fromJson({'currentPage': 1, 'totalPages': 2}).hasMore,
        isTrue,
      );
      expect(
        Pagination.fromJson({'currentPage': 2, 'totalPages': 2}).hasMore,
        isFalse,
      );
    });

    test('preserves an explicit server hasMore value', () {
      final pagination = Pagination.fromJson({
        'currentPage': 1,
        'totalPages': 3,
        'hasMore': false,
      });
      expect(pagination.hasMore, isFalse);
    });
  });
}
