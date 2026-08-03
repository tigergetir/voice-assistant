import 'package:equatable/equatable.dart';

class ContactAlias extends Equatable {
  final String aliasName;
  final String targetName;

  const ContactAlias({
    required this.aliasName,
    required this.targetName,
  });

  @override
  List<Object?> get props => [aliasName, targetName];
}
