import 'package:equatable/equatable.dart';
import '../../domain/entities/sms_result.dart';

class SMSState extends Equatable {
  final SMSResult? lastSmsResult;
  final List<SMSResult> smsHistory;
  final bool isSending;
  final String? lastQuery;

  const SMSState({
    this.lastSmsResult,
    this.smsHistory = const [],
    this.isSending = false,
    this.lastQuery,
  });

  SMSState copyWith({
    SMSResult? lastSmsResult,
    List<SMSResult>? smsHistory,
    bool? isSending,
    String? lastQuery,
  }) {
    return SMSState(
      lastSmsResult: lastSmsResult ?? this.lastSmsResult,
      smsHistory: smsHistory ?? this.smsHistory,
      isSending: isSending ?? this.isSending,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }

  @override
  List<Object?> get props => [lastSmsResult, smsHistory, isSending, lastQuery];
}
