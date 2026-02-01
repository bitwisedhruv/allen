import 'package:get_it/get_it.dart';
import 'package:allen/core/network/gemini_dio_client.dart';
import 'package:allen/features/assistant/data/datasources/gemini_remote_data_source.dart';
import 'package:allen/features/assistant/data/datasources/deepgram_remote_data_source.dart';
import 'package:allen/features/assistant/data/repositories/assistant_repository_impl.dart';
import 'package:allen/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:allen/features/assistant/domain/usecases/get_gemini_response.dart';
import 'package:allen/features/assistant/domain/usecases/transcribe_speech.dart';
import 'package:allen/features/assistant/domain/usecases/speak_text.dart';
import 'package:allen/features/assistant/presentation/bloc/assistant_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Features - Assistant

  // Bloc
  sl.registerFactory(
    () => AssistantBloc(
      getGeminiResponse: sl(),
      transcribeSpeech: sl(),
      speakText: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetGeminiResponse(sl()));
  sl.registerLazySingleton(() => TranscribeSpeech(sl()));
  sl.registerLazySingleton(() => SpeakText(sl()));

  // Repository
  sl.registerLazySingleton<AssistantRepository>(
    () => AssistantRepositoryImpl(
      geminiRemoteDataSource: sl(),
      deepgramRemoteDataSource: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<GeminiRemoteDataSource>(
    () => GeminiRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<DeepgramRemoteDataSource>(
    () => DeepgramRemoteDataSourceImpl(),
  );

  // Core
  sl.registerLazySingleton(() => GeminiDioClient());
}
