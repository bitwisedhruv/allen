import 'package:allen/features/assistant/domain/entities/assistant_message.dart';

abstract class AssistantRepository {
  Stream<String> transcribeSpeech();
  Future<void> stopTranscription();
  Future<AssistantMessage> getGeminiResponse(String prompt);
  Future<String> playTts(String text);
}
