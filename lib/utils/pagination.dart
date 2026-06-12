/// Default page size for list queries.
const int kPageSize = 25;

/// Tracks offset/total for paginated provider state.
class PaginationState {
  int loadedCount = 0;
  int totalCount = 0;
  bool isLoadingMore = false;

  bool get hasMore => loadedCount < totalCount;

  void reset() {
    loadedCount = 0;
    totalCount = 0;
    isLoadingMore = false;
  }

  void setTotal(int total) => totalCount = total;

  void appendPage(int count) => loadedCount += count;
}
