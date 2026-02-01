import 'package:allen/features/assistant/domain/repositories/assistant_repository.dart';

class SpeakText {
  final AssistantRepository repository;

  SpeakText(this.repository);

  Future<void> call(String text) async {
    final path = await repository.playTts(text);
    if (path.isNotEmpty) {
      // Logic to play audio via repository or just return path
      // Actually, let's make the repository handle the playback or return the path
      // for the bloc to play.
    }
  }
}
