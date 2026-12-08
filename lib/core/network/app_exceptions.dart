sealed class AppException implements Exception {
  const AppException();
}

final class InvalidUsernameException extends AppException {
  const InvalidUsernameException();
}

final class DuplicateChannelException extends AppException {
  const DuplicateChannelException(this.username);

  final String username;
}

final class OfflineException extends AppException {
  const OfflineException();
}

final class ChannelUnavailableException extends AppException {
  const ChannelUnavailableException();
}

final class MalformedPageException extends AppException {
  const MalformedPageException();
}

final class NetworkException extends AppException {
  const NetworkException([this.statusCode]);

  final int? statusCode;
}

final class DisallowedUrlException extends AppException {
  const DisallowedUrlException();
}
