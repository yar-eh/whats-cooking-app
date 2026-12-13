class AppException implements Exception {
  final String message;
  final int? statusCode;
  final bool isOffline;

  const AppException({
    required this.message,
    this.statusCode,
    this.isOffline = false,
  });

  @override
  String toString() =>
      'AppException(message: $message, statusCode: $statusCode, isOffline: $isOffline)';
}
