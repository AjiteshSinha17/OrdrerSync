class RetryManager {
  const RetryManager();
  static const int maxRetries = 5;

  /// Gets the retry backoff delay based on the current retry count.
  Duration getDelay(int retryCount) {
    switch (retryCount) {
      case 0:
        return Duration.zero; // Immediate
      case 1:
        return const Duration(seconds: 5);
      case 2:
        return const Duration(seconds: 15);
      case 3:
      case 4:
      default:
        return const Duration(seconds: 60);
    }
  }

  /// Checks if another retry should be attempted.
  bool shouldRetry(int retryCount) {
    return retryCount < maxRetries;
  }
}
