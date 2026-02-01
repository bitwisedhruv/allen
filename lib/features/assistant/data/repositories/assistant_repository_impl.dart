import 'package:audioplayers/audioplayers.dart';
import 'package:allen/features/assistant/data/datasources/deepgram_remote_data_source.dart';
import 'package:allen/features/assistant/data/datasources/gemini_remote_data_source.dart';
import 'package:allen/features/assistant/domain/entities/assistant_message.dart';
import 'package:allen/features/assistant/domain/repositories/assistant_repository.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  final GeminiRemoteDataSource geminiRemoteDataSource;
  final DeepgramRemoteDataSource deepgramRemoteDataSource;
  final AudioPlayer _audioPlayer = AudioPlayer();

  AssistantRepositoryImpl({
    required this.geminiRemoteDataSource,
    required this.deepgramRemoteDataSource,
  });

  @override
  Future<AssistantMessage> getGeminiResponse(String prompt) {
    return geminiRemoteDataSource.getResponse(prompt);
  }

  @override
  Stream<String> transcribeSpeech() {
    return deepgramRemoteDataSource.transcribeLive();
  }

  @override
  Future<void> stopTranscription() {
    return deepgramRemoteDataSource.stopTranscribing();
  }

  @override
  Future<String> playTts(String text) async {
    final path = await deepgramRemoteDataSource.textToSpeech(text);
    if (path.isNotEmpty) {
      await _audioPlayer.play(DeviceFileSource(path));
    }
    return path;
  }
}
