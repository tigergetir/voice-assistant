import '../models/workflow_model.dart';
import '../repository/workflow_repository.dart';

class WorkflowCommandParser {
  final WorkflowRepository _repository;

  WorkflowCommandParser(this._repository);

  WorkflowModel? parse(String text) {
    final lower = text.toLowerCase().trim();

    if (lower.contains('işe') || lower.contains('işe gidiyorum')) {
      return _repository.getById('wf_work');
    }

    if (lower.contains('eve') || lower.contains('eve gidiyorum')) {
      return _repository.getById('wf_home');
    }

    if (lower.contains('toplantı') || lower.contains('toplantı modu')) {
      return _repository.getById('wf_meeting');
    }

    if (lower.contains('gece') || lower.contains('gece modu')) {
      return _repository.getById('wf_night');
    }

    return _repository.getByName(text);
  }
}
