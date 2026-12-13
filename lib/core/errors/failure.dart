import 'package:equatable/equatable.dart';

import 'app_exception.dart';

/// A user-presentable error produced by the data layer.
class Failure extends Equatable {
  const Failure({required this.message, this.isOffline = false});

  factory Failure.fromException(AppException exception) =>
      Failure(message: exception.message, isOffline: exception.isOffline);

  final String message;

  /// True when the problem is connectivity, so cached data may be shown.
  final bool isOffline;

  @override
  List<Object?> get props => [message, isOffline];
}
