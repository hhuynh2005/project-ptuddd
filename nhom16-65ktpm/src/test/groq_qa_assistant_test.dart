import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/features/chatbot/qa_assistant_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('QaAssistantService Groq API & Fallback Tests', () {
    final qaService = QaAssistantService.instance;

    setUp(() {
      qaService.setGroqApiKey('');
    });

    test('1. Khi chua co GROQ_API_KEY, fallback ve tri thuc noi bo', () async {
      final reply = await qaService.askGroqOrFallback('Thể lệ dậy sớm 6h');
      expect(reply.contains('Thử thách Dậy sớm'), isTrue);
    });

    test('2. Khi co GROQ_API_KEY va API phan hoi 200 OK, tra ve cau tra loi cua GPT-OSS', () async {
      qaService.setGroqApiKey('gsk_test_valid_key');
      qaService.setGroqModel(QaAssistantService.modelGptOss120b);

      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'https://api.groq.com/openai/v1/chat/completions');
        expect(request.headers['Authorization'], 'Bearer gsk_test_valid_key');

        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['model'], 'openai/gpt-oss-120b');

        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'role': 'assistant',
                  'content': 'Chào bạn, GoodDeeds Fund luôn minh bạch dòng tiền!',
                }
              }
            ]
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final reply = await qaService.askGroqOrFallback('Quỹ hoạt động ra sao?', client: mockClient);
      expect(reply, 'Chào bạn, GoodDeeds Fund luôn minh bạch dòng tiền!');
    });

    test('3. Tu dong chuyen sang model phu openai/gpt-oss-20b neu model 120b loi', () async {
      qaService.setGroqApiKey('gsk_test_key');
      qaService.setGroqModel(QaAssistantService.modelGptOss120b);

      final modelsCalled = <String>[];
      final mockFallbackClient = MockClient((request) async {
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        final model = payload['model'] as String;
        modelsCalled.add(model);

        if (model == 'openai/gpt-oss-120b') {
          return http.Response('Rate limit', 429);
        }
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'role': 'assistant',
                  'content': 'Phản hồi siêu tốc từ model GPT-OSS 20B (~1000 t/s)!',
                }
              }
            ]
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final reply = await qaService.askGroqOrFallback('Hỏi đáp thử thách', client: mockFallbackClient);
      expect(reply, 'Phản hồi siêu tốc từ model GPT-OSS 20B (~1000 t/s)!');
      expect(modelsCalled, ['openai/gpt-oss-120b', 'openai/gpt-oss-20b']);
    });

    test('3. Khi Groq API bi loi 500 hoac timeout, tu dong fallback an toan', () async {
      qaService.setGroqApiKey('gsk_test_key');

      final mockErrorClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final reply = await qaService.askGroqOrFallback('Số dư quỹ tra cứu ở đâu?', client: mockErrorClient);
      expect(reply.contains('Số dư Quỹ GoodDeeds Fund'), isTrue);
    });
  });
}
