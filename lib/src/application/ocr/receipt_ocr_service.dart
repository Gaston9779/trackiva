import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ReceiptOcrResult {
  const ReceiptOcrResult({
    required this.date,
    required this.time,
    required this.totalAmount,
    required this.vatNumber,
    required this.merchantName,
    required this.category,
    required this.paymentMethod,
    required this.confidence,
    required this.warnings,
    required this.rawText,
  });

  factory ReceiptOcrResult.fromJson(Map<String, dynamic> json) {
    return ReceiptOcrResult(
      date: json['data'] as String?,
      time: json['ora'] as String?,
      totalAmount: (json['importo_totale'] as num?)?.toDouble(),
      vatNumber: json['partita_iva_emittente'] as String?,
      merchantName: json['merchant_name'] as String?,
      category: json['categoria_spesa'] as String? ?? 'altro',
      paymentMethod: json['payment_method'] as String? ?? 'unknown',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      warnings: [
        for (final warning in json['warnings'] as List<dynamic>? ?? [])
          warning.toString(),
      ],
      rawText: json['raw_text'] as String? ?? '',
    );
  }

  final String? date;
  final String? time;
  final double? totalAmount;
  final String? vatNumber;
  final String? merchantName;
  final String category;
  final String paymentMethod;
  final double confidence;
  final List<String> warnings;
  final String rawText;
}

class ReceiptOcrService {
  ReceiptOcrService({http.Client? client}) : _client = client ?? http.Client();

  static const endpoint = String.fromEnvironment('OCR_ENDPOINT');

  final http.Client _client;

  bool get isConfigured => endpoint.isNotEmpty;

  Future<ReceiptOcrResult> extract(XFile image) async {
    if (!isConfigured) {
      throw StateError(
        'OCR_ENDPOINT non configurato. Usa una Supabase Edge Function o un '
        'backend sicuro con OPENAI_API_KEY lato server.',
      );
    }

    final request = http.MultipartRequest('POST', Uri.parse(endpoint));
    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        await image.readAsBytes(),
        filename: image.name,
      ),
    );

    final response = await _client.send(request);
    final body = await response.stream.bytesToString();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('OCR fallito (${response.statusCode}): $body');
    }

    return ReceiptOcrResult.fromJson(
      jsonDecode(body) as Map<String, dynamic>,
    );
  }
}
