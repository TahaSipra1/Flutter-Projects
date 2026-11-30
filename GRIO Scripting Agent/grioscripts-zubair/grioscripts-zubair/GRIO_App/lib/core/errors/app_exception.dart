/// Typed exceptions for GRIO API, network, validation, and streaming errors.
class AppException implements Exception {
  const AppException({
    required this.message,
    this.code = 'unknown_error',
    this.statusCode,
    this.details,
  });

  final String message;
  final String code;
  final int? statusCode;
  final List<ValidationIssue>? details;

  bool get isNetworkError =>
      code == 'network_error' || code == 'timeout_error' || code == 'connection_error';

  bool get isUnauthorized => statusCode == 401 || code == 'unauthorized';

  /// Safe, user-facing error message with zero raw stack/type internals.
  String get userFriendlyMessage {
    switch (code) {
      case 'timeout_error':
        return 'The request took too long to respond. Please check your connection and try again.';
      case 'connection_error':
      case 'network_error':
        return 'Unable to reach the GRIO backend right now. Please verify your network or Settings URL.';
      case 'cancelled':
        return 'Operation cancelled.';
      case 'unauthorized':
        return 'Your session has expired. Please sign in again to continue.';
      default:
        return message.trim().isNotEmpty
            ? message
            : 'Something went wrong. Please try again.';
    }
  }

  /// Normalizes any thrown error into a clean, user-friendly message.
  static String userFriendly(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error is AppException) return error.userFriendlyMessage;
    return fallback;
  }

  @override
  String toString() => 'AppException($code, status: $statusCode): $message';
}

class ValidationIssue {
  const ValidationIssue({
    required this.field,
    required this.message,
    this.code,
  });

  final String field;
  final String message;
  final String? code;

  factory ValidationIssue.fromJson(Map<String, dynamic> json) {
    return ValidationIssue(
      field: (json['field'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      code: json['code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'field': field,
        'message': message,
        if (code != null) 'code': code,
      };
}
