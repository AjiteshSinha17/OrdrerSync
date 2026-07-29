import 'package:equatable/equatable.dart';

/// Base Failure class extending Equatable for easy state comparisons.
abstract class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No Internet Connection']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Connection Timeout']);
}

class ServerFailure extends Failure {
  const ServerFailure({required String message, this.statusCode})
    : super(message);
  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local cache error']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unknown error occurred']);
}
