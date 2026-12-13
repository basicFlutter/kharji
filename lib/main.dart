import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/expenses/data/datasources/local/audio_recorder_service.dart';
import 'features/expenses/data/datasources/local/expense_local_datasource.dart';
import 'features/expenses/data/datasources/local/settings_local_datasource.dart';
import 'features/expenses/data/datasources/remote/ai_expense_remote_datasource.dart';
import 'features/expenses/data/repositories/ai_expense_repository_impl.dart';
import 'features/expenses/data/repositories/expense_repository_impl.dart';
import 'features/expenses/data/repositories/settings_repository_impl.dart';
import 'features/expenses/domain/repositories/ai_expense_repository.dart';
import 'features/expenses/domain/repositories/expense_repository.dart';
import 'features/expenses/domain/repositories/settings_repository.dart';
import 'features/expenses/presentation/pages/home_page.dart';
import 'features/expenses/presentation/providers/expense_provider.dart';
import 'features/expenses/presentation/providers/settings_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VoiceExpenseApp());
}

/// Root widget for the VoiceExpense application.
class VoiceExpenseApp extends StatelessWidget {
  final ExpenseRepository? expenseRepository;
  final SettingsRepository? settingsRepository;
  final AiExpenseRepository? aiExpenseRepository;
  final AudioRecorderGateway? audioRecorder;

  const VoiceExpenseApp({
    super.key,
    this.expenseRepository,
    this.settingsRepository,
    this.aiExpenseRepository,
    this.audioRecorder,
  });

  @override
  Widget build(BuildContext context) {
    final expenseRepo = expenseRepository ??
        ExpenseRepositoryImpl(localDatasource: ExpenseLocalDatasource());
    final settingsRepo = settingsRepository ??
        SettingsRepositoryImpl(localDatasource: SettingsLocalDatasource());
    final aiRepo = aiExpenseRepository ??
        AiExpenseRepositoryImpl(remoteDatasource: AiExpenseRemoteDatasource());
    final recorder = audioRecorder ?? AudioRecorderService();

    return MultiProvider(
      providers: [
        Provider<AiExpenseRepository>.value(value: aiRepo),
        Provider<AudioRecorderGateway>.value(value: recorder),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => ExpenseProvider(expenseRepository: expenseRepo)
            ..loadExpenses(),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => SettingsProvider(settingsRepository: settingsRepo)
            ..loadSettings(),
        ),
      ],
      child: MaterialApp(
        title: 'VoiceExpense',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const HomePage(),
      ),
    );
  }
}
