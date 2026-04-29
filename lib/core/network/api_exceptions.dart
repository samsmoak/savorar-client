/// Exception hierarchy used by the entire app (spec C.3.2). Repositories MUST
/// throw one of these subclasses; BLoCs map them to error states.
abstract class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => '$runtimeType($statusCode): $message';
}

class TimeoutApiException extends ApiException {
  const TimeoutApiException([super.message = 'Request timed out']);
}

class NetworkException extends ApiException {
  const NetworkException([super.message = 'Network unavailable']);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Session expired'])
      : super(statusCode: 401);
}

class ForbiddenException extends ApiException {
  const ForbiddenException([super.message = 'Forbidden'])
      : super(statusCode: 403);
}

class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found'])
      : super(statusCode: 404);
}

class ConflictException extends ApiException {
  const ConflictException(super.message) : super(statusCode: 409);
}

class ValidationException extends ApiException {
  const ValidationException(super.message) : super(statusCode: 400);
}

class RateLimitedException extends ApiException {
  const RateLimitedException(super.message) : super(statusCode: 429);
}

class PaymentRequiredException extends ApiException {
  const PaymentRequiredException(super.message) : super(statusCode: 402);
}

class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode});
}
