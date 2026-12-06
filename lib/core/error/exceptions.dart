import 'package:equatable/equatable.dart';

class ServerException extends Equatable implements Exception {
  const ServerException(this.message);
  final String? message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() {
    return '$message';
  }
}

class NoInternetConnectionException extends ServerException {
  const NoInternetConnectionException([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

class ConflictException extends ServerException {
  const ConflictException([
    super.message = 'A conflict occurred with the current state.',
  ]);
}

class InternalServerErrorException extends ServerException {
  const InternalServerErrorException([
    super.message = 'Server error. Please try again later.',
  ]);
}

class NotFoundException extends ServerException {
  const NotFoundException([
    super.message = 'The requested resource was not found.',
  ]);
}

class FetchDataException extends ServerException {
  const FetchDataException([
    super.message = 'Request timeout. Please try again.',
  ]);
}

class BadRequestException extends ServerException {
  const BadRequestException([
    super.message = 'Invalid request. Please check your input.',
  ]);
}

class UnauthorizedException extends ServerException {
  const UnauthorizedException([
    super.message = 'Authentication required. Please login.',
  ]);
}

class SessionExpiredException extends ServerException {
  const SessionExpiredException([
    super.message = 'Your session has expired. Please login again.',
  ]);
}

class BadCertificateException extends ServerException {
  const BadCertificateException([
    super.message = 'SSL certificate error. Connection is not secure.',
  ]);
}

/// The OTP was wrong or expired. [attemptsLeft] is null when the server
/// doesn't say.
class InvalidOtpException extends BadRequestException {
  const InvalidOtpException({this.attemptsLeft, String? message})
    : super(message ?? 'Invalid verification code.');

  final int? attemptsLeft;

  @override
  List<Object?> get props => [...super.props, attemptsLeft];
}

/// Starting the day was refused because the courier is outside the
/// warehouse zone. [distanceKm] is how far they are, when the server says.
class OutOfWarehouseRangeException extends BadRequestException {
  const OutOfWarehouseRangeException({this.distanceKm, String? message})
    : super(message ?? 'Outside the warehouse zone.');

  final double? distanceKm;

  @override
  List<Object?> get props => [...super.props, distanceKm];
}

/// Email login was refused (`result.success == false`). The server's
/// [message] is a code such as `AccessDenied`, `incorrect` or `not_found`,
/// so the UI shows its own text instead.
class InvalidCredentialsException extends UnauthorizedException {
  const InvalidCredentialsException([
    super.message = 'Incorrect email or password.',
  ]);
}

/// The server couldn't send the OTP SMS (e.g. `sms is not sent`). The
/// server's [message] is not user-facing, so the UI shows its own text.
class OtpSendFailedException extends BadRequestException {
  const OtpSendFailedException([
    super.message = 'Could not send the verification code.',
  ]);
}

/// No courier account uses this email (forgot password, `not_found`).
class EmailNotFoundException extends NotFoundException {
  const EmailNotFoundException([
    super.message = 'No account found for this email.',
  ]);
}
