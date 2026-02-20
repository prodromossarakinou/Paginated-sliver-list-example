abstract class PaginatedApi<T> {
  int get totalPages;
  Future<List<T>> fetchPage(int page);
}
