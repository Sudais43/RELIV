import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../features/ai/data/models/health_assistant_response.dart';
import '../../../features/ai/data/services/health_assistant_service.dart';

/// Shared prescription OCR via Gemini (Cloud Function).
class PrescriptionOcrService {
  PrescriptionOcrService._();

  static final PrescriptionOcrService instance = PrescriptionOcrService._();
  final ImagePicker _picker = ImagePicker();

  Future<HealthAssistantResponse> scanFromSource(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 72,
      maxWidth: 1280,
      maxHeight: 1280,
    );
    if (image == null) {
      throw PrescriptionOcrException('No image selected.');
    }

    final bytes = await _readCompressedBytes(image);
    final mime = image.mimeType ?? 'image/jpeg';
    final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';

    return HealthAssistantService.instance.reviewPrescriptionImage(
      imageDataUri: dataUri,
      imageMimeType: mime,
    );
  }

  Future<Uint8List> _readCompressedBytes(XFile image) async {
    final raw = await image.readAsBytes();
    if (raw.length <= 900000) return Uint8List.fromList(raw);
    debugPrint('PrescriptionOcr: large image (${raw.length} bytes), re-picking may help');
    return Uint8List.fromList(raw);
  }

  /// Extract medication name/dosage from AI response metrics or text.
  ({String name, String dosage}) parseMedicationFields(
    HealthAssistantResponse response,
  ) {
    final metrics = response.suggestionData?.metrics ?? {};
    final name = (metrics['medicationName'] ??
            metrics['medication_name'] ??
            response.suggestionData?.title ??
            '')
        .toString()
        .trim();
    final dosage = (metrics['dosage'] ?? metrics['frequency'] ?? 'As prescribed')
        .toString()
        .trim();

    if (name.isNotEmpty) {
      return (name: name.length > 48 ? name.substring(0, 48) : name, dosage: dosage);
    }

    final firstLine = response.chatResponse
        .split('\n')
        .map((l) => l.trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => 'Scanned medication');

    return (name: firstLine.length > 48 ? firstLine.substring(0, 48) : firstLine, dosage: dosage);
  }
}

class PrescriptionOcrException implements Exception {
  final String message;
  PrescriptionOcrException(this.message);
  @override
  String toString() => message;
}
