import 'dart:async';
import 'package:allen/features/assistant/domain/entities/assistant_message.dart';
import 'package:allen/features/assistant/domain/usecases/get_gemini_response.dart';
import 'package:allen/features/assistant/domain/usecases/transcribe_speech.dart';
import 'package:allen/features/assistant/domain/usecases/speak_text.dart';
import 'package:allen/features/assistant/presentation/bloc/assistant_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AssistantBloc extends Bloc<AssistantEvent, AssistantState> {
  final GetGeminiResponse getGeminiResponse;
  final TranscribeSpeech transcribeSpeech;
  final SpeakText speakText;
  StreamSubscription? _transcriptionSubscription;

  AssistantBloc({
    required this.getGeminiResponse,
    required this.transcribeSpeech,
    required this.speakText,
  }) : super(const AssistantState()) {
    on<StartListeningEvent>(_onStartListening);
    on<StopListeningEvent>(_onStopListening);
    on<SendMessageEvent>(_onSendMessage);
    on<TranscriptionUpdatedEvent>(_onTranscriptionUpdated);
  }

  Future<void> _onTranscriptionUpdated(
    TranscriptionUpdatedEvent event,
    Emitter<AssistantState> emit,
  ) async {
    emit(state.copyWith(currentTranscription: event.text));
  }

  Future<void> _onStartListening(
    StartListeningEvent event,
    Emitter<AssistantState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AssistantStatus.listening,
        currentTranscription: '',
      ),
    );
    _transcriptionSubscription?.cancel();
    _transcriptionSubscription = transcribeSpeech().listen(
      (text) {
        add(TranscriptionUpdatedEvent(text));
      },
      onDone: () {
        add(StopListeningEvent());
      },
    );
  }

  Future<void> _onStopListening(
    StopListeningEvent event,
    Emitter<AssistantState> emit,
  ) async {
    await _transcriptionSubscription?.cancel();
    _transcriptionSubscription = null;

    if (state.currentTranscription.isNotEmpty) {
      emit(state.copyWith(status: AssistantStatus.processing));
      add(SendMessageEvent(state.currentTranscription));
    } else {
      emit(state.copyWith(status: AssistantStatus.idle));
    }
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<AssistantState> emit,
  ) async {
    final userMessage = AssistantMessage(
      content: event.text,
      role: MessageRole.user,
      type: MessageType.text,
    );

    emit(
      state.copyWith(
        messages: [...state.messages, userMessage],
        status: AssistantStatus.processing,
        currentTranscription: '',
      ),
    );

    try {
      final response = await getGeminiResponse(event.text);
      emit(
        state.copyWith(
          messages: [...state.messages, response],
          status: AssistantStatus.responding,
        ),
      );

      // Play TTS for AI response
      if (response.type == MessageType.text) {
        await speakText(response.content);
      }

      // Return to idle after response is spoken
      emit(state.copyWith(status: AssistantStatus.idle));
    } catch (e) {
      emit(state.copyWith(status: AssistantStatus.idle, error: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _transcriptionSubscription?.cancel();
    return super.close();
  }
}
