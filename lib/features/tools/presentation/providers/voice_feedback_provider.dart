import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../../../../core/services/open_router_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VoiceFeedbackState {
  final bool isRecording;
  final bool isProcessing;
  final bool isSpeaking;
  final String transcript;
  final String? feedback;
  final bool hasMicPermission;
  final String? error;
  final List<Map<String, dynamic>> pastSessions;

  const VoiceFeedbackState({
    this.isRecording = false,
    this.isProcessing = false,
    this.isSpeaking = false,
    this.transcript = '',
    this.feedback,
    this.hasMicPermission = false,
    this.error,
    this.pastSessions = const [],
  });

  VoiceFeedbackState copyWith({
    bool? isRecording,
    bool? isProcessing,
    bool? isSpeaking,
    String? transcript,
    String? feedback,
    bool? hasMicPermission,
    String? error,
    List<Map<String, dynamic>>? pastSessions,
  }) {
    return VoiceFeedbackState(
      isRecording: isRecording ?? this.isRecording,
      isProcessing: isProcessing ?? this.isProcessing,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      transcript: transcript ?? this.transcript,
      feedback: feedback ?? this.feedback,
      hasMicPermission: hasMicPermission ?? this.hasMicPermission,
      error: error,
      pastSessions: pastSessions ?? this.pastSessions,
    );
  }
}

class VoiceFeedbackNotifier extends StateNotifier<VoiceFeedbackState> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final OpenRouterService _aiService;

  VoiceFeedbackNotifier(this._aiService) : super(const VoiceFeedbackState()) {
    _initSpeech();
    _initTts();
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done') {
           stopRecording(autoSubmit: true);
        }
      },
      onError: (e) => state = state.copyWith(error: 'Speech to text error: $e'),
    );
    state = state.copyWith(hasMicPermission: available);
  }

  Future<void> _initTts() async {
    await _tts.setLanguage("en-IN");
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    _tts.setCompletionHandler(() {
      state = state.copyWith(isSpeaking: false);
    });
  }

  Future<void> startRecording() async {
    if (!state.hasMicPermission) {
      state = state.copyWith(error: 'Microphone permission denied.');
      return;
    }

    state = state.copyWith(isRecording: true, transcript: '', feedback: null, error: null);

    await _speech.listen(
      onResult: (result) {
        state = state.copyWith(transcript: result.recognizedWords);
      },
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 3),
      localeId: 'en_IN',
    );
  }

  Future<void> stopRecording({bool autoSubmit = false}) async {
    await _speech.stop();
    state = state.copyWith(isRecording: false);

    if (autoSubmit && state.transcript.isNotEmpty) {
      _analyzeSpeech(state.transcript);
    }
  }

  Future<void> _analyzeSpeech(String text) async {
    if (text.trim().length < 5) {
      state = state.copyWith(error: 'Audio too short for analysis.');
      return;
    }

    state = state.copyWith(isProcessing: true, error: null);

    try {
      final prompt = '''
You are a public speaking and communication coach for Indian students.
Analyze this raw transcript of their speech: "$text"

Provide direct, encouraging feedback using this format:
🌟 **Strengths**: [1-2 short bullet points on what they did well, grammar, vocabulary]
📈 **Areas to Improve**: [1-2 short bullet points on filler words, clarity, phrasing]
🗣 **Better Way to Say It**: [Rewrite a sentence from their speech to sound more professional but natural]
''';

      final response = await _aiService.getChatCompletion([
        {'role': 'system', 'content': 'You are a warm, expert communication coach.'},
        {'role': 'user', 'content': prompt}
      ]);

      state = state.copyWith(
        isProcessing: false,
        feedback: response,
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Analysis failed: $e',
      );
    }
  }

  Future<void> speakFeedback() async {
    if (state.feedback == null) return;
    
    if (state.isSpeaking) {
      await _tts.stop();
      state = state.copyWith(isSpeaking: false);
      return;
    }

    state = state.copyWith(isSpeaking: true);
    
    // Clean markdown before speaking
    String cleanText = state.feedback!
        .replaceAll('**', '')
        .replaceAll('🌟', '')
        .replaceAll('📈', '')
        .replaceAll('🗣', '');
    
    await _tts.speak(cleanText);
  }

  void resetSession() {
    _tts.stop();
    state = state.copyWith(
      transcript: '',
      feedback: null,
      isSpeaking: false,
      isRecording: false,
      isProcessing: false,
      error: null,
    );
  }
}

final voiceFeedbackProvider = StateNotifierProvider<VoiceFeedbackNotifier, VoiceFeedbackState>((ref) {
  return VoiceFeedbackNotifier(OpenRouterService());
});
