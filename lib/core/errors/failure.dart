import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure({required this.message});

  @override
  List<Object> get props => [message];
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Network error. Check your connection.'});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Local cache error.'});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Requested resource not found.'});
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.message = 'An unexpected error occurred.'});
}

class StorageFailure extends Failure {
  const StorageFailure({required super.message});
}

