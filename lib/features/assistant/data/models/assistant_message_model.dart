import 'package:allen/features/assistant/domain/entities/assistant_message.dart';

class AssistantMessageModel extends AssistantMessage {
  const AssistantMessageModel({
    required super.content,
    required super.type,
    required super.role,
    super.imageUrl,
  });

  factory AssistantMessageModel.fromJson(Map<String, dynamic> json) {
    final text =
        json['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';

    // Logic to detect if it's an image request or has an image url
    // For now, assuming text
    return AssistantMessageModel(
      content: text,
      type: MessageType.text,
      role: MessageRole.assistant,
    );
  }
}
