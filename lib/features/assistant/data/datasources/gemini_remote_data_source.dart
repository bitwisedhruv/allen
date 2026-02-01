import 'package:allen/core/network/gemini_dio_client.dart';
import 'package:allen/features/assistant/data/models/assistant_message_model.dart';

abstract class GeminiRemoteDataSource {
  Future<AssistantMessageModel> getResponse(String prompt);
}

class GeminiRemoteDataSourceImpl implements GeminiRemoteDataSource {
  final GeminiDioClient dioClient;

  GeminiRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<AssistantMessageModel> getResponse(String prompt) async {
    final response = await dioClient.dio.post(
      '/models/gemini-2.5-flash:generateContent',
      data: {
        "contents": [
          {
            "parts": [
              {"text": prompt},
            ],
          },
        ],
        "generationConfig": {
          "temperature": 1,
          "topK": 40,
          "topP": 0.95,
          "maxOutputTokens": 8192,
          "responseMimeType": "text/plain",
        },
      },
    );

    // Parsing logic here
    return AssistantMessageModel.fromJson(response.data);
  }
}
