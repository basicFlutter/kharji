import 'dart:typed_data';

import '../../../../core/error/result.dart';
import '../entities/ai_settings.dart';
import '../entities/expense.dart';

/// Contract for extracting structured expenses from text or direct audio via AI.
abstract class AiExpenseRepository {
  Future<Result<List<Expense>>> extractFromText({
    required String text,
    required AiSettings settings,
  });

  Future<Result<List<Expense>>> extractFromAudio({
    required Uint8List audioBytes,
    required String mimeType,
    required AiSettings settings,
  });
}

