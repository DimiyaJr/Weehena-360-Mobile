class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.original});

  final String message;
  final int? statusCode;
  final Object? original;

  @override
  String toString() => message;
}
