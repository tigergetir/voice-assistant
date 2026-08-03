import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../error/failures.dart';

abstract class BaseState<T> {
  final bool isLoading;
  final Failure? failure;
  final T? data;

  const BaseState({
    this.isLoading = false,
    this.failure,
    this.data,
  });
}

abstract class BaseStateNotifier<S> extends StateNotifier<S> {
  BaseStateNotifier(super.state);

  void handleFailure(Failure failure) {
    // Override in subclass to handle failures
  }
}
