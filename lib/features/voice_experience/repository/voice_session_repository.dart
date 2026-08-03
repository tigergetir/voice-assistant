import '../domain/models/voice_session.dart';
import '../domain/repositories/voice_experience_repository_interface.dart';

class VoiceSessionRepository implements IVoiceExperienceRepository {
  final List<VoiceSession> _sessions = [];

  @override
  Future<void> saveSession(VoiceSession session) async {
    final index = _sessions.indexWhere((s) => s.sessionId == session.sessionId);
    if (index >= 0) {
      _sessions[index] = session;
    } else {
      _sessions.add(session);
    }
  }

  @override
  Future<VoiceSession?> getSessionById(String id) async {
    try {
      return _sessions.firstWhere((s) => s.sessionId == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<VoiceSession>> getAllSessions() async {
    return List.unmodifiable(_sessions);
  }

  @override
  Future<VoiceSession?> getLatestSession() async {
    if (_sessions.isEmpty) return null;
    return _sessions.last;
  }

  @override
  Future<void> clearSessions() async {
    _sessions.clear();
  }
}
