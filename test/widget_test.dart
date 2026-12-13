import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharji/core/error/result.dart';
import 'package:kharji/features/expenses/data/datasources/local/audio_recorder_service.dart';
import 'package:kharji/features/expenses/domain/entities/ai_settings.dart';
import 'package:kharji/features/expenses/domain/entities/expense.dart';
import 'package:kharji/features/expenses/domain/entities/expense_category.dart';
import 'package:kharji/features/expenses/domain/repositories/ai_expense_repository.dart';
import 'package:kharji/features/expenses/domain/repositories/expense_repository.dart';
import 'package:kharji/features/expenses/domain/repositories/settings_repository.dart';
import 'package:kharji/features/expenses/presentation/widgets/review_expenses_sheet.dart';
import 'package:kharji/main.dart';

class _FakeExpenseRepository implements ExpenseRepository {
  final List<Expense> _items;
  int _nextId = 100;

  _FakeExpenseRepository(this._items);

  @override
  Future<Result<List<Expense>>> getExpenses() async =>
      Success(List<Expense>.from(_items));

  @override
  Future<Result<List<Expense>>> addExpenses(List<Expense> expenses) async {
    final saved = expenses.map((e) => e.copyWith(id: _nextId++)).toList();
    _items.insertAll(0, saved.reversed);
    return Success(saved);
  }

  @override
  Future<Result<void>> deleteExpense(int id) async {
    _items.removeWhere((e) => e.id == id);
    return const Success(null);
  }
}

class _FakeSettingsRepository implements SettingsRepository {
  AiSettings stored;

  _FakeSettingsRepository({AiSettings? initial})
      : stored = initial ?? AiSettings.defaults();

  @override
  Future<Result<AiSettings>> loadSettings() async => Success(stored);

  @override
  Future<Result<void>> saveSettings(AiSettings settings) async {
    stored = settings;
    return const Success(null);
  }
}

class _FakeAiExpenseRepository implements AiExpenseRepository {
  @override
  Future<Result<List<Expense>>> extractFromText({
    required String text,
    required AiSettings settings,
  }) async {
    return Success([
      Expense(
        title: 'قهوه',
        amount: 250000,
        category: ExpenseCategory.food,
        createdAt: DateTime(2026, 12, 13, 12, 0),
      ),
      Expense(
        title: 'بنزین',
        amount: 400000,
        category: ExpenseCategory.transport,
        createdAt: DateTime(2026, 12, 13, 12, 0),
      ),
    ]);
  }

  @override
  Future<Result<List<Expense>>> extractFromAudio({
    required Uint8List audioBytes,
    required String mimeType,
    required AiSettings settings,
  }) async {
    return const Success([]);
  }
}

class _FakeAudioRecorder implements AudioRecorderGateway {
  bool permissionGranted = true;
  bool openedSettings = false;
  bool started = false;

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<void> startRecording() async {
    started = true;
  }

  @override
  Future<String?> stopRecording() async => null;

  @override
  Future<void> cancelRecording() async {
    started = false;
  }

  @override
  Future<void> deleteFile(String? path) async {}

  @override
  Future<void> openAppSettings() async {
    openedSettings = true;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  testWidgets('renders empty state when no expenses exist', (tester) async {
    await tester.pumpWidget(
      VoiceExpenseApp(
        expenseRepository: _FakeExpenseRepository([]),
        settingsRepository: _FakeSettingsRepository(),
        aiExpenseRepository: _FakeAiExpenseRepository(),
        audioRecorder: _FakeAudioRecorder(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('هنوز هزینه‌ای ثبت نکردی؛ دکمه میکروفون رو بزن!'),
      findsOneWidget,
    );
  });

  testWidgets('opens settings sheet and saves API settings', (tester) async {
    final settingsRepo = _FakeSettingsRepository();
    await tester.pumpWidget(
      VoiceExpenseApp(
        expenseRepository: _FakeExpenseRepository([]),
        settingsRepository: settingsRepo,
        aiExpenseRepository: _FakeAiExpenseRepository(),
        audioRecorder: _FakeAudioRecorder(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('تنظیمات هوش مصنوعی'), findsOneWidget);

    await tester.tap(find.text('OpenRouter'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'sk-or-test-key');
    await tester.tap(find.text('ذخیره تنظیمات'));
    await tester.pumpAndSettle();

    expect(settingsRepo.stored.provider, AiProvider.openRouter);
    expect(settingsRepo.stored.model, 'google/gemini-2.5-flash');
    expect(settingsRepo.stored.apiKey, 'sk-or-test-key');
  });

  testWidgets('extracts multi-expense text, opens review sheet, and saves', (
    tester,
  ) async {
    final expenseRepo = _FakeExpenseRepository([]);
    await tester.pumpWidget(
      VoiceExpenseApp(
        expenseRepository: expenseRepo,
        settingsRepository: _FakeSettingsRepository(
          initial: const AiSettings(
            provider: AiProvider.geminiDirect,
            model: 'gemini-2.5-flash',
            apiKey: 'AIzaTestKey',
          ),
        ),
        aiExpenseRepository: _FakeAiExpenseRepository(),
        audioRecorder: _FakeAudioRecorder(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      '۲۵۰ تومن قهوه و ۴۰۰ تومن بنزین',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('تایید هزینه‌های استخراج‌شده'), findsOneWidget);
    await tester.tap(find.text('ذخیره همه در دیتابیس ✓'));
    await tester.pumpAndSettle();

    expect(expenseRepo._items.length, 2);
    expect(find.text('قهوه'), findsWidgets);
    expect(find.text('بنزین'), findsWidgets);
  });

  testWidgets('shows permission notice with settings action when mic denied', (
    tester,
  ) async {
    final recorder = _FakeAudioRecorder()..permissionGranted = false;
    await tester.pumpWidget(
      VoiceExpenseApp(
        expenseRepository: _FakeExpenseRepository([]),
        settingsRepository: _FakeSettingsRepository(
          initial: const AiSettings(
            provider: AiProvider.geminiDirect,
            model: 'gemini-2.5-flash',
            apiKey: 'AIzaTestKey',
          ),
        ),
        aiExpenseRepository: _FakeAiExpenseRepository(),
        audioRecorder: recorder,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.mic_rounded).last);
    await tester.pumpAndSettle();

    expect(find.text('تنظیمات گوشی'), findsOneWidget);
    await tester.tap(find.text('تنظیمات گوشی'));
    await tester.pumpAndSettle();
    expect(recorder.openedSettings, isTrue);
  });

  testWidgets('shows recording bar and cancels recording cleanly', (
    tester,
  ) async {
    final recorder = _FakeAudioRecorder()..permissionGranted = true;
    await tester.pumpWidget(
      VoiceExpenseApp(
        expenseRepository: _FakeExpenseRepository([]),
        settingsRepository: _FakeSettingsRepository(
          initial: const AiSettings(
            provider: AiProvider.geminiDirect,
            model: 'gemini-2.5-flash',
            apiKey: 'AIzaTestKey',
          ),
        ),
        aiExpenseRepository: _FakeAiExpenseRepository(),
        audioRecorder: recorder,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.mic_rounded).last);
    await tester.pump();

    expect(find.text('ارسال به AI'), findsOneWidget);
    expect(find.text('لغو'), findsOneWidget);

    await tester.tap(find.text('لغو'));
    await tester.pump();

    expect(find.text('ارسال به AI'), findsNothing);
    expect(recorder.started, isFalse);
  });

  testWidgets('review sheet edits and returns confirmed expenses', (
    tester,
  ) async {
    List<Expense>? confirmed;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  confirmed = await ReviewExpensesSheet.show(
                    context,
                    expenses: [
                      Expense(
                        title: 'قهوه',
                        amount: 250000,
                        category: ExpenseCategory.food,
                        createdAt: DateTime(2026, 12, 13),
                      ),
                    ],
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('تایید هزینه‌های استخراج‌شده'), findsOneWidget);
    await tester.tap(find.text('ذخیره همه در دیتابیس ✓'));
    await tester.pumpAndSettle();

    expect(confirmed, isNotNull);
    expect(confirmed!.length, 1);
    expect(confirmed!.first.title, 'قهوه');
    expect(confirmed!.first.amount, 250000);
  });
}
