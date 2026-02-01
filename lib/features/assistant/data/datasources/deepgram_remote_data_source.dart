import 'dart:async';
import 'dart:io';
import 'package:deepgram_speech_to_text/deepgram_speech_to_text.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

abstract class DeepgramRemoteDataSource {
  Stream<String> transcribeLive();
  Future<void> stopTranscribing();
  Future<String> textToSpeech(String text);
}

class DeepgramTranscript {
  final String text;
  final bool isFinal;
  DeepgramTranscript(this.text, this.isFinal);
}

class DeepgramRemoteDataSourceImpl implements DeepgramRemoteDataSource {
  late Deepgram deepgram;
  final AudioRecorder _recorder = AudioRecorder();
  StreamController<String>? _transcriptController;
  StreamSubscription? _liveSubscription;
  Timer? _silenceTimer;
  static const int silenceThresholdMs = 1500;

  DeepgramRemoteDataSourceImpl() {
    final apiKey = dotenv.env['DEEPGRAM_API_KEY'] ?? '';
    deepgram = Deepgram(apiKey);
  }

  @override
  Stream<String> transcribeLive() {
    _transcriptController?.close();
    _transcriptController = StreamController<String>();
    _startRecording();
    return _transcriptController!.stream;
  }

  Future<void> _startRecording() async {
    if (await _recorder.hasPermission()) {
      const config = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      );

      final audioStream = await _recorder.startStream(config);

      _liveSubscription = deepgram.listen
          .live(
            audioStream,
            queryParams: {
              'model': 'nova-2',
              'interim_results': 'true',
              'language': 'en-US',
              'smart_format': 'true',
              'endpointing': 300,
            },
          )
          .listen((res) {
            final transcript = res.transcript;

            if (transcript != null && transcript.isNotEmpty) {
              _transcriptController?.add(transcript);

              // Reset and start silence timer
              _silenceTimer?.cancel();
              _silenceTimer = Timer(
                const Duration(milliseconds: silenceThresholdMs),
                () {
                  stopTranscribing();
                },
              );
            }
          });
    }
  }

  @override
  Future<void> stopTranscribing() async {
    _silenceTimer?.cancel();
    _silenceTimer = null;
    await _recorder.stop();
    await _liveSubscription?.cancel();
    _liveSubscription = null;

    if (_transcriptController != null && !_transcriptController!.isClosed) {
      _transcriptController!.close();
    }
  }

  @override
  Future<String> textToSpeech(String text) async {
    final response = await deepgram.speak.text(text);
    if (response.data != null) {
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/assistant_response.mp3');
      await file.writeAsBytes(response.data!);
      return file.path;
    }
    return '';
  }
}
