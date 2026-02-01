import 'package:allen/features/assistant/domain/repositories/assistant_repository.dart';

class TranscribeSpeech {
  final AssistantRepository repository;

  TranscribeSpeech(this.repository);

  Stream<String> call() {
    return repository.transcribeSpeech();
  }
}

class StopTranscription {
  final AssistantRepository repository;

  StopTranscription(this.repository);

  Future<void> call() {
    return repository.stopTranscription();
  }
}
