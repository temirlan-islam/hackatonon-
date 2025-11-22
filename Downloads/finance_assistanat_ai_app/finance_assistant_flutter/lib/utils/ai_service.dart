import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String apiKey = 'sk-b78cada5a61c42188e095daf0ce76c5f';
  static const String baseUrl = 'https://api.deepseek.com/v1/chat/completions';

  Future<String> getResponse(String userMessage, String context, {String language = 'ru'}) async {
    try {
      final isRu = language == 'ru';
      final systemMessage = isRu
          ? 'Ты финансовый ассистент. Помогай пользователю с вопросами о финансах. Отвечай на русском языке. Контекст: $context'
          : 'You are a financial assistant. Help the user with financial questions. Respond in English. Context: $context';
      
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'deepseek-chat',
          'messages': [
            {
              'role': 'system',
              'content': systemMessage,
            },
            {
              'role': 'user',
              'content': userMessage,
            }
          ],
          'temperature': 0.7,
          'max_tokens': 1000,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['choices'] != null && data['choices'].isNotEmpty) {
          return data['choices'][0]['message']['content'] as String;
        } else {
          return isRu 
              ? 'Извините, не удалось получить ответ от AI.'
              : 'Sorry, failed to get response from AI.';
        }
      } else {
        final errorMsg = isRu 
            ? 'Ошибка при обращении к AI (код: ${response.statusCode})'
            : 'Error accessing AI (code: ${response.statusCode})';
        return errorMsg;
      }
    } catch (e) {
      final isRu = language == 'ru';
      return isRu
          ? 'Извините, не удалось получить ответ. Проверьте подключение к интернету. Ошибка: $e'
          : 'Sorry, failed to get response. Check your internet connection. Error: $e';
    }
  }
}

