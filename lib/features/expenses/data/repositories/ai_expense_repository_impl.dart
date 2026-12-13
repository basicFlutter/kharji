import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/ai_settings.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/ai_expense_repository.dart';
import '../datasources/remote/ai_expense_remote_datasource.dart';
import '../models/expense_model.dart';

/// Repository translating AI remote calls into domain [Result] values.
class AiExpenseRepositoryImpl implements AiExpenseRepository {
  final AiExpenseRemoteDatasource _remoteDatasource;

  AiExpenseRepositoryImpl({
    required AiExpenseRemoteDatasource remoteDatasource,
  }) : _remoteDatasource = remoteDatasource;

  @override
  Future<Result<List<Expense>>> extractFromText({
    required String text,
    required AiSettings settings,
  }) {
    if (text.trim().isEmpty) {
      return Future.value(
        const Error(ValidationFailure('لطفاً متن هزینه را وارد کنید.')),
      );
    }
    return _guardAiCall(
      settings: settings,
      call: () => _remoteDatasource.extractFromText(
        text: text.trim(),
        settings: settings,
      ),
    );
  }

  @override
  Future<Result<List<Expense>>> extractFromAudio({
    required Uint8List audioBytes,
    required String mimeType,
    required AiSettings settings,
  }) {
    return _guardAiCall(
      settings: settings,
      call: () => _remoteDatasource.extractFromAudio(
        audioBytes: audioBytes,
        mimeType: mimeType,
        settings: settings,
      ),
    );
  }

  Future<Result<List<Expense>>> _guardAiCall({
    required AiSettings settings,
    required Future<List<ExpenseModel>> Function() call,
  }) async {
    if (!settings.hasApiKey) {
      return const Error(MissingApiKeyFailure());
    }

    try {
      final models = await call();
      return Success(models.map((m) => m.toEntity()).toList());
    } on SocketException {
      return const Error(NetworkFailure());
    } on TimeoutException {
      return const Error(NetworkFailure());
    } on http.ClientException {
      return const Error(NetworkFailure());
    } on AiHttpException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        return Error(
          ServerFailure(
            'کلید API نامعتبر است یا دسترسی لازم را ندارد.',
            statusCode: e.statusCode,
          ),
        );
      }
      if (e.statusCode == 429) {
        return Error(
          ServerFailure(
            'سهمیه درخواست به سرویس AI تمام شده است.',
            statusCode: e.statusCode,
          ),
        );
      }
      return Error(
        ServerFailure(
          'خطای سرویس هوش مصنوعی (کد ${e.statusCode}).',
          statusCode: e.statusCode,
        ),
      );
    } on FormatException {
      return const Error(InvalidAiResponseFailure());
    } catch (_) {
      return const Error(InvalidAiResponseFailure());
    }
  }
}

