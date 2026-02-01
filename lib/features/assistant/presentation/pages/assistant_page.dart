import 'package:allen/features/assistant/domain/entities/assistant_message.dart';
import 'package:allen/features/assistant/presentation/bloc/assistant_bloc.dart';
import 'package:allen/features/assistant/presentation/bloc/assistant_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocBuilder<AssistantBloc, AssistantState>(
        builder: (context, state) {
          final status = state.status;
          final isListening = status == AssistantStatus.listening;
          final isProcessing = status == AssistantStatus.processing;

          return SafeArea(
            child: Stack(
              children: [
                // Messages List
                Column(
                  children: [
                    const SizedBox(height: 40),
                    if (state.messages.isNotEmpty)
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 20,
                          ),
                          itemCount: state.messages.length,
                          itemBuilder: (context, index) {
                            final msg = state.messages[index];
                            final isUser = msg.role == MessageRole.user;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: AnimatedOpacity(
                                opacity: 1.0,
                                duration: const Duration(milliseconds: 500),
                                child: Align(
                                  alignment: isUser
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                          0.8,
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: isUser
                                          ? Colors.white.withAlpha(25)
                                          : Colors.blue.withAlpha(25),
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: isUser
                                            ? Colors.white10
                                            : Colors.blue.withAlpha(51),
                                      ),
                                    ),
                                    child: Text(
                                      msg.content,
                                      style: TextStyle(
                                        color: isUser
                                            ? Colors.white
                                            : Colors.blue.shade100,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(height: 200), // Spacing for mic and text
                  ],
                ),

                // Transcription Text
                Align(
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.1),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child:
                          status == AssistantStatus.listening ||
                              status == AssistantStatus.processing
                          ? Text(
                              isProcessing
                                  ? 'Processing...'
                                  : state.currentTranscription,
                              key: ValueKey(
                                isProcessing
                                    ? 'processing'
                                    : state.currentTranscription,
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w300,
                                letterSpacing: -0.5,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),

                // Animated Microphone Button
                AnimatedAlign(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOutCubic,
                  alignment: isListening
                      ? const Alignment(-0.8, 0.9)
                      : const Alignment(0, 0.9),
                  child: _MicButton(
                    isListening: isListening,
                    isProcessing: isProcessing,
                    pulseAnimation: _pulseController,
                    onPressed: () {
                      if (isListening) {
                        context.read<AssistantBloc>().add(StopListeningEvent());
                      } else {
                        context.read<AssistantBloc>().add(
                          StartListeningEvent(),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  final bool isListening;
  final bool isProcessing;
  final Animation<double> pulseAnimation;
  final VoidCallback onPressed;

  const _MicButton({
    required this.isListening,
    required this.isProcessing,
    required this.pulseAnimation,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isProcessing ? null : onPressed,
      child: AnimatedBuilder(
        animation: pulseAnimation,
        builder: (context, child) {
          final scale = 1.0 + (isListening ? 0 : pulseAnimation.value * 0.1);
          return Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isListening ? Colors.blue : Colors.white).withAlpha(
                    (76 * (isListening ? 1.0 : pulseAnimation.value)).toInt(),
                  ),
                  blurRadius: isListening ? 40 : 20,
                  spreadRadius: isListening ? 10 : 2,
                ),
              ],
            ),
            child: Transform.scale(
              scale: scale,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isListening ? Colors.blue.shade600 : Colors.white10,
                  border: Border.all(
                    color: isListening ? Colors.blue.shade300 : Colors.white24,
                    width: 2,
                  ),
                ),
                child: Icon(
                  isListening ? LucideIcons.circleStop : LucideIcons.mic,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
