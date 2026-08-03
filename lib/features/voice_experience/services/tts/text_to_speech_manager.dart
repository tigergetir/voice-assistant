import 'dart:async';

class TTSItem {
  final String id;
  final String text;
  final bool isPriority;
  final Completer<void> completer;

  TTSItem({
    required this.id,
    required this.text,
    this.isPriority = false,
  }) : completer = Completer<void>();
}

enum TTSState { idle, speaking, paused, stopped }

class TextToSpeechManager {
  final List<TTSItem> _queue = [];
  TTSState _state = TTSState.idle;
  double _speechRate = 1.0;
  double _pitch = 1.0;
  double _volume = 1.0;
  TTSItem? _currentItem;

  void Function()? onStart;
  void Function()? onCompletion;
  void Function(String error)? onError;

  TTSState get state => _state;
  double get speechRate => _speechRate;
  double get pitch => _pitch;
  double get volume => _volume;
  bool get isSpeaking => _state == TTSState.speaking;
  TTSItem? get currentItem => _currentItem;
  int get queueLength => _queue.length;

  void setSpeechRate(double rate) {
    _speechRate = rate.clamp(0.5, 2.0);
  }

  void setPitch(double pitch) {
    _pitch = pitch.clamp(0.5, 2.0);
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
  }

  Future<void> speak(String text, {String? id}) async {
    final itemId = id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final item = TTSItem(id: itemId, text: text, isPriority: false);
    _queue.add(item);
    _processQueue();
    return item.completer.future;
  }

  Future<void> speakPriority(String text, {String? id}) async {
    final itemId = id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final item = TTSItem(id: itemId, text: text, isPriority: true);
    
    // Stop current speech if any, and place priority item at head of queue
    if (_state == TTSState.speaking && _currentItem != null) {
      _stopCurrentSilently();
    }
    _queue.insert(0, item);
    _processQueue();
    return item.completer.future;
  }

  void _stopCurrentSilently() {
    if (_currentItem != null && !_currentItem!.completer.isCompleted) {
      _currentItem!.completer.complete();
    }
    _currentItem = null;
    _state = TTSState.idle;
  }

  void _processQueue() {
    if (_state == TTSState.speaking || _queue.isEmpty) return;

    _currentItem = _queue.removeAt(0);
    _state = TTSState.speaking;
    onStart?.call();

    // Simulated speech processing duration based on text length and speechRate
    final durationMs = ((_currentItem!.text.length * 60) / _speechRate).round().clamp(100, 5000);

    Timer(Duration(milliseconds: durationMs), () {
      if (_state == TTSState.speaking && _currentItem != null) {
        if (!_currentItem!.completer.isCompleted) {
          _currentItem!.completer.complete();
        }
        _currentItem = null;
        _state = TTSState.idle;
        onCompletion?.call();
        _processQueue();
      }
    });
  }

  void pause() {
    if (_state == TTSState.speaking) {
      _state = TTSState.paused;
    }
  }

  void resume() {
    if (_state == TTSState.paused) {
      _state = TTSState.speaking;
    }
  }

  void stop() {
    if (_currentItem != null && !_currentItem!.completer.isCompleted) {
      _currentItem!.completer.complete();
    }
    _currentItem = null;
    _queue.clear();
    _state = TTSState.stopped;
    onCompletion?.call();
    _state = TTSState.idle;
  }

  void cancelCurrent() {
    if (_currentItem != null && !_currentItem!.completer.isCompleted) {
      _currentItem!.completer.complete();
    }
    _currentItem = null;
    _state = TTSState.idle;
    onCompletion?.call();
    _processQueue();
  }

  void clearQueue() {
    for (final item in _queue) {
      if (!item.completer.isCompleted) {
        item.completer.complete();
      }
    }
    _queue.clear();
  }
}
