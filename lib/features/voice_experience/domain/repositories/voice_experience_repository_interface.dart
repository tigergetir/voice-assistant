import '../models/voice_session.dart';

abstract class IVoiceExperienceRepository {
  Future<void> saveSession(VoiceSession session);
  Future<VoiceSession?> getSessionById(String id);
  Future<List<VoiceSession>> getAllSessions();
  Future<VoiceSession?> getLatestSession();
  Future<void> clearSessions();
}
