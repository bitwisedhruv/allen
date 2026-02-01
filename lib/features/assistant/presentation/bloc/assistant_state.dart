import 'package:allen/features/assistant/domain/entities/assistant_message.dart';
import 'package:equatable/equatable.dart';

enum AssistantStatus { idle, listening, processing, responding }

abstract class AssistantEvent extends Equatable {
  const AssistantEvent();

  @override
  List<Object?> get props => [];
}

class StartListeningEvent extends AssistantEvent {}

class StopListeningEvent extends AssistantEvent {}

class TranscriptionUpdatedEvent extends AssistantEvent {
  final String text;
  final bool isFinal;
  const TranscriptionUpdatedEvent(this.text, {this.isFinal = false});

  @override
  List<Object?> get props => [text, isFinal];
}

class SendMessageEvent extends AssistantEvent {
  final String text;
  const SendMessageEvent(this.text);

  @override
  List<Object?> get props => [text];
}

class AssistantState extends Equatable {
  final List<AssistantMessage> messages;
  final AssistantStatus status;
  final String currentTranscription;
  final String? error;

  const AssistantState({
    this.messages = const [],
    this.status = AssistantStatus.idle,
    this.currentTranscription = '',
    this.error,
  });

  AssistantState copyWith({
    List<AssistantMessage>? messages,
    AssistantStatus? status,
    String? currentTranscription,
    String? error,
  }) {
    return AssistantState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      currentTranscription: currentTranscription ?? this.currentTranscription,
      error: error,
    );
  }

  bool get isListening => status == AssistantStatus.listening;
  bool get isLoading => status == AssistantStatus.processing;

  @override
  List<Object?> get props => [messages, status, currentTranscription, error];
}
