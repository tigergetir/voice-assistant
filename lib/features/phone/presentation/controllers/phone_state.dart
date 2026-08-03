import 'package:equatable/equatable.dart';
import '../../domain/entities/call_result.dart';

class PhoneState extends Equatable {
  final CallResult? lastCallResult;
  final List<CallResult> callHistory;
  final bool isCalling;
  final String? lastQuery;

  const PhoneState({
    this.lastCallResult,
    this.callHistory = const [],
    this.isCalling = false,
    this.lastQuery,
  });

  PhoneState copyWith({
    CallResult? lastCallResult,
    List<CallResult>? callHistory,
    bool? isCalling,
    String? lastQuery,
  }) {
    return PhoneState(
      lastCallResult: lastCallResult ?? this.lastCallResult,
      callHistory: callHistory ?? this.callHistory,
      isCalling: isCalling ?? this.isCalling,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }

  @override
  List<Object?> get props => [lastCallResult, callHistory, isCalling, lastQuery];
}
