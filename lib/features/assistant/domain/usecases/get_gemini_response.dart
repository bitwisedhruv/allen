import 'package:allen/features/assistant/domain/entities/assistant_message.dart';
import 'package:allen/features/assistant/domain/repositories/assistant_repository.dart';

class GetGeminiResponse {
  final AssistantRepository repository;

  GetGeminiResponse(this.repository);

  Future<AssistantMessage> call(String prompt) {
    return repository.getGeminiResponse(prompt);
  }
}
