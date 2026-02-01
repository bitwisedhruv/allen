import 'package:equatable/equatable.dart';

enum MessageType { text, image }

enum MessageRole { user, assistant }

class AssistantMessage extends Equatable {
  final String content;
  final MessageType type;
  final MessageRole role;
  final String? imageUrl;

  const AssistantMessage({
    required this.content,
    required this.type,
    required this.role,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [content, type, role, imageUrl];
}
