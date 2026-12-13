import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_sheet_shell.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/ai_settings.dart';
import '../providers/settings_provider.dart';

/// Bottom sheet for configuring AI provider, multimodal model, and API key.
class SettingsSheet extends StatefulWidget {
  const SettingsSheet({super.key});

  /// Opens the settings modal bottom sheet and returns `true` when saved.
  static Future<bool> show(BuildContext context) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SettingsSheet(),
    );
    return result ?? false;
  }

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late AiProvider _selectedProvider;
  late TextEditingController _modelController;
  late TextEditingController _apiKeyController;
  bool _obscureApiKey = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final current = context.read<SettingsProvider>().settings;
    _selectedProvider = current.provider;
    _modelController = TextEditingController(text: current.model);
    _apiKeyController = TextEditingController(text: current.apiKey);
  }

  @override
  void dispose() {
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  void _selectProvider(AiProvider provider) {
    final currentModel = _modelController.text.trim();
    final isUsingOtherDefault = AiProvider.values.any(
      (p) => p != provider && p.defaultModel == currentModel,
    );
    setState(() {
      _selectedProvider = provider;
      if (currentModel.isEmpty || isUsingOtherDefault) {
        _modelController.text = provider.defaultModel;
      }
    });
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final provider = context.read<SettingsProvider>();
    final saved = await provider.saveSettings(
      AiSettings(
        provider: _selectedProvider,
        model: _modelController.text.trim(),
        apiKey: _apiKeyController.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (saved) {
      Navigator.of(context).pop(true);
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetShell(
      title: 'تنظیمات هوش مصنوعی',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('سرویس‌دهنده (پشتیبانی از ویس مستقیم)'),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _ProviderTab(
                  label: AiProvider.geminiDirect.displayName,
                  selected: _selectedProvider == AiProvider.geminiDirect,
                  onTap: () => _selectProvider(AiProvider.geminiDirect),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ProviderTab(
                  label: AiProvider.openRouter.displayName,
                  selected: _selectedProvider == AiProvider.openRouter,
                  onTap: () => _selectProvider(AiProvider.openRouter),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _FieldLabel('مدل چندرسانه‌ای (Multimodal)'),
          const SizedBox(height: 6),
          AppTextField(
            controller: _modelController,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            hintText: _selectedProvider.defaultModel,
          ),
          const SizedBox(height: 14),
          const _FieldLabel('کلید API (ذخیره امن روی گوشی)'),
          const SizedBox(height: 6),
          AppTextField(
            controller: _apiKeyController,
            obscureText: _obscureApiKey,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            hintText: _selectedProvider == AiProvider.geminiDirect
                ? 'AIzaSy...'
                : 'sk-or-v1-...',
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscureApiKey = !_obscureApiKey),
              icon: Icon(
                _obscureApiKey
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 18),
          AppPrimaryButton(
            label: 'ذخیره تنظیمات',
            isLoading: _isSaving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        color: AppColors.textMuted,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ProviderTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ProviderTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.emerald.withValues(alpha: 0.14)
          : AppColors.bgSurface.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.emerald : AppColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.emeraldLight : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

