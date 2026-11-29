import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Dịch vụ Trợ lý Hỏi Đáp Thông Minh (AI Q&A Assistant Service)
/// Hỗ trợ gọi Groq Cloud API (Llama 3.3 70B) và tự động fallback về tri thức cục bộ
/// Phụ trách: Nguyễn Văn Huỳnh (Nhóm trưởng)
class QaAssistantService {
  QaAssistantService._internal() {
    // Tự động nạp GROQ_API_KEY từ file .env nếu có
    if (!kIsWeb) {
      loadFromEnvFile('.env');
    }
  }

  static final QaAssistantService instance = QaAssistantService._internal();

  static const String modelGptOss120b = 'openai/gpt-oss-120b';
  static const String modelGptOss20b = 'openai/gpt-oss-20b';

  String _groqApiKey = const String.fromEnvironment('GROQ_API_KEY', defaultValue: '');
  String _groqModel = const String.fromEnvironment(
    'GROQ_MODEL',
    defaultValue: modelGptOss120b,
  );

  /// Cấu hình hoặc ghi đè API Key từ file .env hoặc lúc runtime
  void setGroqApiKey(String key) {
    _groqApiKey = key.trim();
  }

  /// Chọn model suy luận: 'openai/gpt-oss-120b' hoặc 'openai/gpt-oss-20b'
  void setGroqModel(String model) {
    _groqModel = model.trim();
  }

  String get groqApiKey => _groqApiKey;
  String get groqModel => _groqModel;
  bool get hasGroqApiKey => _groqApiKey.isNotEmpty;

  /// Đọc tự động file .env ở thư mục chạy ứng dụng
  void loadFromEnvFile([String path = '.env']) {
    try {
      final file = File(path);
      if (file.existsSync()) {
        final lines = file.readAsLinesSync();
        for (final line in lines) {
          final trimmed = line.trim();
          if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
          final splitIdx = trimmed.indexOf('=');
          if (splitIdx > 0) {
            final key = trimmed.substring(0, splitIdx).trim();
            final value = trimmed.substring(splitIdx + 1).trim();
            if (key == 'GROQ_API_KEY' && value.isNotEmpty) {
              setGroqApiKey(value);
            } else if (key == 'GROQ_MODEL' && value.isNotEmpty) {
              setGroqModel(value);
            }
          }
        }
      }
    } catch (_) {
      // Bỏ qua lỗi truy cập file khi chạy môi trường hạn chế
    }
  }

  /// Gọi Groq Cloud API với cơ chế dự phòng 2 tầng:
  /// Tầng 1: Model chính (openai/gpt-oss-120b)
  /// Tầng 2: Model phụ siêu tốc (openai/gpt-oss-20b)
  /// Tầng 3: Tri thức nội bộ Offline-First
  Future<String> askGroqOrFallback(String query, {http.Client? client}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return answerQuestion('');
    }

    if (!hasGroqApiKey) {
      return answerQuestion(cleanQuery);
    }

    final httpClient = client ?? http.Client();
    final candidateModels = [
      _groqModel,
      _groqModel == modelGptOss120b ? modelGptOss20b : modelGptOss120b,
    ];

    try {
      for (final modelName in candidateModels) {
        try {
          final response = await httpClient
              .post(
                Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
                headers: {
                  'Authorization': 'Bearer $_groqApiKey',
                  'Content-Type': 'application/json; charset=utf-8',
                },
                body: jsonEncode({
                  'model': modelName,
                  'messages': [
                    {
                      'role': 'system',
                      'content':
                          'Bạn là Trợ lý AI của GoodDeeds Fund (Nhóm 16 - Lớp 65KTPM). Hãy trả lời ngắn gọn, thân thiện, súc tích bằng tiếng Việt về quy chế thử thách việc tốt, hướng dẫn nộp minh chứng AI OCR và đối soát Sổ Quỹ Thu - Chi minh bạch.',
                    },
                    {'role': 'user', 'content': cleanQuery},
                  ],
                  'temperature': 0.7,
                  'max_tokens': 512,
                }),
              )
              .timeout(const Duration(seconds: 8));

          if (response.statusCode == 200) {
            final data = jsonDecode(utf8.decode(response.bodyBytes))
                as Map<String, dynamic>;
            final choices = data['choices'] as List<dynamic>?;
            if (choices != null && choices.isNotEmpty) {
              final first = choices.first as Map<String, dynamic>;
              final message = first['message'] as Map<String, dynamic>?;
              final content = message?['content'] as String?;
              if (content != null && content.trim().isNotEmpty) {
                return content.trim();
              }
            }
          }
          debugPrint('[GroqAPI] Model $modelName phản hồi ${response.statusCode}, chuyển model tiếp theo...');
        } catch (innerError) {
          debugPrint('[GroqAPI] Lỗi model $modelName ($innerError), thử model dự phòng...');
        }
      }
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }

    return answerQuestion(cleanQuery);
  }

  /// Cơ sở tri thức trả lời tự động cho GoodDeeds Fund
  final List<Map<String, dynamic>> _knowledgeBase = [
    {
      'keywords': ['quỹ', 'số dư', 'tiền', 'bao nhiêu'],
      'reply':
          '💡 Số dư Quỹ GoodDeeds Fund hiện tại được bảo vệ và đồng bộ trực tiếp từ SQLite Database. Bạn có thể xem con số chính xác tại Trang chủ (Dashboard) hoặc tab Sổ Quỹ!',
    },
    {
      'keywords': ['dậy sớm', '6h', 'giờ', 'sáng'],
      'reply':
          '⏰ Thể lệ Thử thách Dậy sớm:\n- Bạn cần chụp ảnh bàn học, đồng hồ hoặc báo thức trước 6:00 sáng.\n- AI OCR sẽ tự động quét định dạng giờ (HH:mm) trên ảnh để xác thực sơ bộ.\n- Mức tài trợ: +20.000 đ vào quỹ khi Admin duyệt!',
    },
    {
      'keywords': ['ocr', 'ảnh', 'mờ', 'chụp', 'minh chứng'],
      'reply':
          '📸 Mẹo nộp minh chứng thành công:\n- Đặt camera vuông góc với đồng hồ / trang sách.\n- Đảm bảo đủ ánh sáng, không bị lóa đèn.\n- Giữ nét chữ rõ ràng để Google ML Kit nhận diện chính xác 100%!',
    },
    {
      'keywords': ['giải ngân', 'chi', 'rút', 'từ thiện', 'trường'],
      'reply':
          '🤝 Quy định Giải ngân Từ thiện:\n- Mọi khoản chi giải ngân bắt buộc phải có biên nhận, ảnh sao kê hoặc hóa đơn chuyển khoản thực tế.\n- Dữ liệu chi được công khai minh bạch 100% trong Sổ Quỹ và biểu đồ tài chính!',
    },
    {
      'keywords': ['admin', 'duyệt', 'từ chối', 'kiểm duyệt'],
      'reply':
          '🛡️ Quy trình Phê duyệt:\n- Minh chứng sau khi nộp sẽ ở trạng thái "Chờ duyệt".\n- Admin đối chiếu kết quả OCR và ảnh thực tế.\n- Khi Admin bấm "Duyệt", số tiền tài trợ sẽ tự động được cộng vào Quỹ chung!',
    },
  ];

  /// Gợi ý câu hỏi nhanh (Quick Prompts)
  final List<String> quickPrompts = [
    'Thể lệ dậy sớm trước 6:00 sáng?',
    'Số dư quỹ tra cứu ở đâu?',
    'Mẹo chụp ảnh để AI OCR đọc rõ?',
    'Quy chế giải ngân từ thiện?',
  ];

  /// Xử lý câu hỏi của người dùng và trả lời
  String answerQuestion(String query) {
    final lower = query.toLowerCase().trim();
    if (lower.isEmpty) {
      return 'Bạn có câu hỏi nào về quy chế hay cách nộp minh chứng không? Mình luôn sẵn sàng hỗ trợ!';
    }

    for (final item in _knowledgeBase) {
      final keywords = item['keywords'] as List<String>;
      for (final kw in keywords) {
        if (lower.contains(kw)) {
          return item['reply'] as String;
        }
      }
    }

    return 'Cảm ơn câu hỏi của bạn! Trợ lý AI đang tiếp tục học hỏi thêm. Bạn có thể xem chi tiết trong mục Thử thách hoặc liên hệ Nhóm trưởng Huỳnh (2351170599) nhé!';
  }
}
