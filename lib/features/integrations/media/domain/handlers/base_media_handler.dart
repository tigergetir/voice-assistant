import '../entities/media_result.dart';

abstract class BaseMediaHandler {
  String get name;
  Future<MediaResult> execute(Map<String, dynamic> params);
}
