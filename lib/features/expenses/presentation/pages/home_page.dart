import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/persian_formatter.dart';
import '../../data/datasources/local/audio_recorder_service.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/ai_expense_repository.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/bottom_input_dock.dart';
import '../widgets/category_donut_card.dart';
import '../widgets/hero_summary_card.dart';
import '../widgets/review_expenses_sheet.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/transaction_card.dart';

/// Main dashboard screen displaying monthly summary, donut chart, and list.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _textController = TextEditingController();
  final Stopwatch _recordingWatch = Stopwatch();
  Timer? _recordingTimer;

  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  bool _isProcessingAi = false;
  String _processingLabel = 'در حال پردازش با هوش مصنوعی...';
  String? _pendingAudioPath;

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _textController.dispose();
    super.dispose();
  }

  void _showNotice(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: (actionLabel != null && onAction != null)
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: AppColors.emeraldLight,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }

  Future<void> _openSettings() async {
    final saved = await SettingsSheet.show(context);
    if (saved && mounted) {
      _showNotice('تنظیمات API ذخیره شد ✓');
    }
  }

  Future<void> _startRecording() async {
    final settingsProvider = context.read<SettingsProvider>();
    if (!settingsProvider.hasApiKey) {
      _showNotice('لطفاً ابتدا کلید API را در تنظیمات وارد کنید.');
      await _openSettings();
      return;
    }

    final recorder = context.read<AudioRecorderGateway>();
    final granted = await recorder.hasPermission();
    if (!mounted) return;

    if (!granted) {
      _showNotice(
        'دسترسی میکروفون داده نشد؛ برای ضبط ویس آن را فعال کنید.',
        actionLabel: 'تنظیمات گوشی',
        onAction: recorder.openAppSettings,
      );
      return;
    }

    if (_pendingAudioPath != null) {
      await recorder.deleteFile(_pendingAudioPath);
      _pendingAudioPath = null;
    }

    try {
      await recorder.startRecording();
      if (!mounted) return;
      _recordingWatch
        ..reset()
        ..start();
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _recordingDuration = _recordingWatch.elapsed);
      });
      setState(() {
        _isRecording = true;
        _recordingDuration = Duration.zero;
      });
    } catch (_) {
      _showNotice('خطا در شروع ضبط صدا، لطفاً دوباره تلاش کنید.');
    }
  }

  Future<void> _cancelRecording() async {
    _recordingTimer?.cancel();
    _recordingWatch.stop();
    final recorder = context.read<AudioRecorderGateway>();
    await recorder.cancelRecording();
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _recordingDuration = Duration.zero;
    });
  }

  Future<void> _stopAndSendRecording() async {
    _recordingTimer?.cancel();
    _recordingWatch.stop();
    final elapsedMs = _recordingWatch.elapsedMilliseconds;

    final recorder = context.read<AudioRecorderGateway>();
    final filePath = await recorder.stopRecording();
    if (!mounted) return;

    setState(() {
      _isRecording = false;
      _recordingDuration = Duration.zero;
    });

    if (elapsedMs < 1000 || filePath == null) {
      await recorder.deleteFile(filePath);
      _showNotice('صدایی ضبط نشد، لطفاً دوباره تلاش کنید.');
      return;
    }

    final file = File(filePath);
    if (!await file.exists() || await file.length() < 1024) {
      await recorder.deleteFile(filePath);
      if (mounted) {
        _showNotice('صدایی ضبط نشد، لطفاً دوباره تلاش کنید.');
      }
      return;
    }

    _pendingAudioPath = filePath;
    await _sendAudioFile(filePath);
  }

  Future<void> _sendAudioFile(String filePath) async {
    final settingsProvider = context.read<SettingsProvider>();
    final recorder = context.read<AudioRecorderGateway>();
    final aiRepo = context.read<AiExpenseRepository>();

    setState(() {
      _isProcessingAi = true;
      _processingLabel =
          'در حال ارسال مستقیم ویس به ${settingsProvider.settings.model}...';
    });

    final audioBytes = await File(filePath).readAsBytes();
    final result = await aiRepo.extractFromAudio(
      audioBytes: audioBytes,
      mimeType: 'audio/mp4',
      settings: settingsProvider.settings,
    );

    if (!mounted) return;
    setState(() => _isProcessingAi = false);

    await result.fold(
      (failure) async {
        if (failure is MissingApiKeyFailure) {
          _showNotice(failure.message);
          await _openSettings();
        } else if (failure is NetworkFailure) {
          _showNotice(
            failure.message,
            actionLabel: 'تلاش مجدد',
            onAction: () => _sendAudioFile(filePath),
          );
        } else {
          await recorder.deleteFile(filePath);
          _pendingAudioPath = null;
          _showNotice(failure.message);
        }
      },
      (extracted) async {
        await recorder.deleteFile(filePath);
        _pendingAudioPath = null;
        await _reviewAndSave(extracted);
      },
    );
  }

  Future<void> _submitText(String text) async {
    final settingsProvider = context.read<SettingsProvider>();
    if (!settingsProvider.hasApiKey) {
      _showNotice('لطفاً ابتدا کلید API را در تنظیمات وارد کنید.');
      await _openSettings();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isProcessingAi = true;
      _processingLabel =
          'در حال تحلیل متن با ${settingsProvider.settings.model}...';
    });

    final aiRepo = context.read<AiExpenseRepository>();
    final result = await aiRepo.extractFromText(
      text: text,
      settings: settingsProvider.settings,
    );

    if (!mounted) return;
    setState(() => _isProcessingAi = false);

    await result.fold(
      (failure) async {
        if (failure is MissingApiKeyFailure) {
          _showNotice(failure.message);
          await _openSettings();
        } else if (failure is NetworkFailure) {
          _showNotice(
            failure.message,
            actionLabel: 'تلاش مجدد',
            onAction: () => _submitText(text),
          );
        } else {
          _showNotice(failure.message);
        }
      },
      (extracted) async {
        _textController.clear();
        await _reviewAndSave(extracted);
      },
    );
  }

  Future<void> _reviewAndSave(List<Expense> extracted) async {
    final confirmed = await ReviewExpensesSheet.show(
      context,
      expenses: extracted,
    );
    if (confirmed == null || confirmed.isEmpty || !mounted) return;

    final expenseProvider = context.read<ExpenseProvider>();
    final saved = await expenseProvider.addExpenses(confirmed);
    if (!mounted) return;

    if (saved) {
      final count = PersianFormatter.formatNumber(confirmed.length);
      _showNotice('$count هزینه جدید ثبت شد ✓');
    } else if (expenseProvider.errorMessage != null) {
      _showNotice(expenseProvider.errorMessage!);
    }
  }

  Future<void> _deleteExpense(int? id) async {
    if (id == null) return;
    final provider = context.read<ExpenseProvider>();
    final deleted = await provider.deleteExpense(id);
    if (!mounted) return;
    if (deleted) {
      _showNotice('تراکنش حذف شد');
    } else if (provider.errorMessage != null) {
      _showNotice(provider.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final expenseProvider = context.watch<ExpenseProvider>();
    final expenses = expenseProvider.expenses;

    return Scaffold(
      body: Stack(
        children: [
          const _AmbientBackground(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _AppHeader(onOpenSettings: _openSettings),
                Expanded(
                  child: expenseProvider.isLoading && expenses.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.emerald,
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.emerald,
                          backgroundColor: AppColors.bgSheet,
                          onRefresh: expenseProvider.loadExpenses,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                            children: [
                              HeroSummaryCard(
                                monthlyTotal: expenseProvider.monthlyTotal,
                                todayTotal: expenseProvider.todayTotal,
                                topCategoryLabel:
                                    expenseProvider.topCategoryLabel,
                                monthLabel:
                                    PersianFormatter.persianMonthYear(now),
                              ),
                              const SizedBox(height: 16),
                              CategoryDonutCard(
                                categoryTotals: expenseProvider.categoryTotals,
                                transactionCount:
                                    expenseProvider.currentMonthExpenses.length,
                              ),
                              const SizedBox(height: 20),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'تراکنش‌های اخیر',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textMain,
                                      ),
                                    ),
                                    Text(
                                      'برای حذف به چپ بکشید',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textDim,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (expenses.isEmpty)
                                const _EmptyExpensesView()
                              else
                                ...expenses.map(
                                  (expense) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Dismissible(
                                      key: ValueKey(
                                        expense.id ??
                                            '${expense.title}_${expense.createdAt.microsecondsSinceEpoch}',
                                      ),
                                      direction: DismissDirection.endToStart,
                                      background: Container(
                                        alignment: Alignment.centerLeft,
                                        padding: const EdgeInsets.only(left: 20),
                                        decoration: BoxDecoration(
                                          color: AppColors.rose.withValues(
                                            alpha: 0.2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppColors.rose.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: AppColors.roseLight,
                                        ),
                                      ),
                                      onDismissed: (_) =>
                                          _deleteExpense(expense.id),
                                      child: TransactionCard(
                                        expense: expense,
                                        onDelete: () =>
                                            _deleteExpense(expense.id),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: BottomInputDock(
                textController: _textController,
                isRecording: _isRecording,
                recordingDuration: _recordingDuration,
                isProcessingAi: _isProcessingAi,
                processingLabel: _processingLabel,
                onSubmitText: _submitText,
                onStartRecording: _startRecording,
                onCancelRecording: _cancelRecording,
                onSendRecording: _stopAndSendRecording,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.emerald.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7],
                ),
              ),
            ),
          ),
          Positioned(
            top: 280,
            left: -90,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.amber.withValues(alpha: 0.11),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppHeader extends StatelessWidget {
  final VoidCallback onOpenSettings;

  const _AppHeader({required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.emerald, AppColors.emeraldDark],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.emeraldGlow,
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  size: 20,
                  color: AppColors.textOnEmerald,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'VoiceExpense',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: AppColors.textMain,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.emerald,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.emerald,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'پردازش مستقیم ویس با AI',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.emerald,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Material(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onOpenSettings,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.settings_outlined,
                  size: 20,
                  color: AppColors.textMain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyExpensesView extends StatelessWidget {
  const _EmptyExpensesView();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Text('🎙️', style: TextStyle(fontSize: 32)),
          SizedBox(height: 10),
          Text(
            'هنوز هزینه‌ای ثبت نکردی؛ دکمه میکروفون رو بزن!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
