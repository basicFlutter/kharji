import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../domain/entities/ai_settings.dart';
import '../../models/expense_model.dart';

/// Exception thrown when the AI HTTP endpoint returns a non-2xx status code.
class AiHttpException implements Exception {
  final int statusCode;
  final String message;

  const AiHttpException(this.statusCode, this.message);
}

/// Remote datasource calling Gemini Direct or OpenRouter multimodal APIs.
class AiExpenseRemoteDatasource {
  static const Duration _timeout = Duration(seconds: 35);

  static const String _systemPrompt = '''
تو یک دستیار هوشمند ثبت هزینه‌های روزانه به زبان فارسی هستی.
از متن یا فایل صوتی کاربر، یک یا چند هزینه را استخراج کن و فقط یک JSON معتبر برگردان.
قوانین مهم:
1. تمام مبالغ را به عدد صحیح به تومان تبدیل کن (مثلاً «دویست و پنجاه تومن» یعنی 250000 و «۴۰۰ تومن» یعنی 400000).
2. عنوان هر هزینه کوتاه و واضح به فارسی باشد.
3. دسته‌بندی هر هزینه باید دقیقاً یکی از این ۷ مورد باشد:
خوراک، حمل‌ونقل، خرید، قبوض و خانه، سلامت، تفریح، سایر
4. خروجی فقط و فقط با این ساختار JSON باشد:
{"expenses":[{"title":"قهوه","amount":250000,"category":"خوراک"}]}
''';

  final http.Client _client;

  AiExpenseRemoteDatasource({http.Client? client})
      : _client = client ?? http.Client();

  /// Sends free-form Persian [text] to the configured AI provider.
  Future<List<ExpenseModel>> extractFromText({
    required String text,
    required AiSettings settings,
  }) {
    return switch (settings.provider) {
      AiProvider.geminiDirect => _callGemini(
          settings: settings,
          parts: [
            {'text': '$_systemPrompt\n\nورودی کاربر: $text'},
          ],
        ),
      AiProvider.openRouter => _callOpenRouter(
          settings: settings,
          userContent: text,
        ),
    };
  }

  /// Sends raw audio bytes directly (no STT step) to the configured AI provider.
  Future<List<ExpenseModel>> extractFromAudio({
    required Uint8List audioBytes,
    required String mimeType,
    required AiSettings settings,
  }) {
    final base64Audio = base64Encode(audioBytes);
    final format = _audioFormatFromMime(mimeType);

    return switch (settings.provider) {
      AiProvider.geminiDirect => _callGemini(
          settings: settings,
          parts: [
            {'text': _systemPrompt},
            {
              'inlineData': {
                'mimeType': mimeType,
                'data': base64Audio,
              },
            },
          ],
        ),
      AiProvider.openRouter => _callOpenRouter(
          settings: settings,
          userContent: [
            {'type': 'text', 'text': 'هزینه‌های داخل این فایل صوتی را استخراج کن.'},
            {
              'type': 'input_audio',
              'input_audio': {
                'data': base64Audio,
                'format': format,
              },
            },
          ],
        ),
    };
  }

  Future<List<ExpenseModel>> _callGemini({
    required AiSettings settings,
    required List<Map<String, dynamic>> parts,
  }) async {
    final model = Uri.encodeComponent(settings.model.trim());
    final apiKey = Uri.encodeQueryComponent(settings.apiKey.trim());
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
    );

    final response = await _client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {'parts': parts},
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
              'temperature': 0.1,
            },
          }),
        )
        .timeout(_timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiHttpException(response.statusCode, response.body);
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw const FormatException('Empty Gemini candidates.');
    }

    final content = candidates.first['content'] as Map<String, dynamic>?;
    final respParts = content?['parts'] as List?;
    final rawText = respParts?.first['text']?.toString() ?? '';
    return ExpenseModel.parseAiResponseList(rawText);
  }

  Future<List<ExpenseModel>> _callOpenRouter({
    required AiSettings settings,
    required dynamic userContent,
  }) async {
    final uri = Uri.parse('https://openrouter.ai/api/v1/chat/completions');

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${settings.apiKey.trim()}',
            'X-Title': 'VoiceExpense',
          },
          body: jsonEncode({
            'model': settings.model.trim(),
            'temperature': 0.1,
            'response_format': {'type': 'json_object'},
            'messages': [
              {'role': 'system', 'content': _systemPrompt},
              {'role': 'user', 'content': userContent},
            ],
          }),
        )
        .timeout(_timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiHttpException(response.statusCode, response.body);
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = decoded['choices'] as List?;
    if (choices == null || choices.isEmpty) {
      throw const FormatException('Empty OpenRouter choices.');
    }

    final message = choices.first['message'] as Map<String, dynamic>?;
    final rawText = message?['content']?.toString() ?? '';
    return ExpenseModel.parseAiResponseList(rawText);
  }

  String _audioFormatFromMime(String mimeType) {
    final lower = mimeType.toLowerCase();
    if (lower.contains('wav')) return 'wav';
    if (lower.contains('mp3') || lower.contains('mpeg')) return 'mp3';
    if (lower.contains('ogg')) return 'ogg';
    return 'm4a';
  }
}

