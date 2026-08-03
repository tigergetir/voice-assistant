import 'package:equatable/equatable.dart';

class SMSCommandPayload extends Equatable {
  final String contactTarget;
  final String messageBody;

  const SMSCommandPayload({
    required this.contactTarget,
    required this.messageBody,
  });

  @override
  List<Object?> get props => [contactTarget, messageBody];
}
