import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/persian_formatter.dart';

/// Bottom action dock supporting text input, live voice recording, and loading.
class BottomInputDock extends StatelessWidget {
  final TextEditingController textController;
  final ValueChanged<String> onSubmitText;
  final VoidCallback onStartRecording;
  final VoidCallback? onCancelRecording;
  final VoidCallback? onSendRecording;
  final bool isRecording;
  final Duration recordingDuration;
  final bool isProcessingAi;
  final String processingLabel;

  const BottomInputDock({
    super.key,
    required this.textController,
    required this.onSubmitText,
    required this.onStartRecording,
    this.onCancelRecording,
    this.onSendRecording,
    this.isRecording = false,
    this.recordingDuration = Duration.zero,
    this.isProcessingAi = false,
    this.processingLabel = 'در حال پردازش با هوش مصنوعی...',
  });

  void _handleSend() {
    final text = textController.text.trim();
    if (text.isEmpty) return;
    onSubmitText(text);
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (isProcessingAi) {
      content = _AiLoadingPill(label: processingLabel);
    } else if (isRecording) {
      content = _RecordingBar(
        duration: recordingDuration,
        onCancel: onCancelRecording ?? () {},
        onSend: onSendRecording ?? () {},
      );
    } else {
      content = _NormalInputRow(
        textController: textController,
        onSend: _handleSend,
        onStartRecording: onStartRecording,
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.bgApp.withValues(alpha: 0),
            AppColors.bgApp.withValues(alpha: 0.94),
            AppColors.bgApp,
          ],
          stops: const [0.0, 0.28, 1.0],
        ),
      ),
      child: content,
    );
  }
}

class _NormalInputRow extends StatelessWidget {
  final TextEditingController textController;
  final VoidCallback onSend;
  final VoidCallback onStartRecording;

  const _NormalInputRow({
    required this.textController,
    required this.onSend,
    required this.onStartRecording,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 54,
            padding: const EdgeInsets.only(right: 14, left: 6),
            decoration: BoxDecoration(
              color: AppColors.bgInput,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.slate.withValues(alpha: 0.22),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: textController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'مثلاً: ۲۵۰ تومن قهوه و ۴۰۰ تومن بنزین...',
                      hintStyle: TextStyle(
                        color: AppColors.textDim,
                        fontSize: 12.5,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                Material(
                  color: AppColors.emerald.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: onSend,
                    borderRadius: BorderRadius.circular(14),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.send_rounded,
                        size: 18,
                        color: AppColors.emerald,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.emerald, AppColors.emeraldDark],
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: AppColors.emeraldGlow,
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onStartRecording,
              borderRadius: BorderRadius.circular(22),
              child: const Icon(
                Icons.mic_rounded,
                size: 26,
                color: AppColors.textOnEmerald,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecordingBar extends StatefulWidget {
  final Duration duration;
  final VoidCallback onCancel;
  final VoidCallback onSend;

  const _RecordingBar({
    required this.duration,
    required this.onCancel,
    required this.onSend,
  });

  @override
  State<_RecordingBar> createState() => _RecordingBarState();
}

class _RecordingBarState extends State<_RecordingBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.emerald.withValues(alpha: 0.2),
            AppColors.bgSheet.withValues(alpha: 0.96),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.emerald.withValues(alpha: 0.55),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.emerald.withValues(alpha: 0.25),
            blurRadius: 30,
          ),
        ],
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final dotOpacity = 0.25 + (0.75 * _controller.value);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Opacity(
                    opacity: dotOpacity,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.rose,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 42,
                    child: Text(
                      PersianFormatter.formatDuration(widget.duration),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    children: List.generate(8, (i) {
                      final phase = (_controller.value + (i * 0.13)) % 1.0;
                      final wave = 1.0 - (2.0 * (phase - 0.5)).abs();
                      final height = 6.0 + (18.0 * wave);
                      return Container(
                        width: 3.5,
                        height: height,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: AppColors.emerald,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                ],
              ),
              Row(
                children: [
                  Material(
                    color: AppColors.rose.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: widget.onCancel,
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          'لغو',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.roseLight,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Material(
                    color: AppColors.emerald,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: widget.onSend,
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Text(
                          'ارسال به AI',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOnEmerald,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AiLoadingPill extends StatelessWidget {
  final String label;

  const _AiLoadingPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.bgSheet.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.amber.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.amberGlow,
            blurRadius: 28,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.amberLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
