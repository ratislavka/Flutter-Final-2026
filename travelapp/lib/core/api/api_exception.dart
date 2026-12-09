sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NoConnectionException extends ApiException {
  const NoConnectionException([
    super.message =
        'No network connection. Check your connection and try again.',
  ]);
}

class ServerException extends ApiException {
  const ServerException(this.statusCode, [String? detail])
    : super(detail ?? 'The server returned status $statusCode.');

  final int statusCode;
}

class NotFoundException extends ApiException {
  const NotFoundException([
    super.message = 'The requested resource was not found.',
  ]);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Authentication is required.']);
}

class ClientException extends ApiException {
  const ClientException(this.statusCode, super.message);

  final int statusCode;
}

class BadResponseException extends ApiException {
  const BadResponseException([
    super.message = 'The server returned an invalid response.',
  ]);
}
