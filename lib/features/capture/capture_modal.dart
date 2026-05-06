import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/app_database.dart';
import '../../data/database/tables/notes_table.dart';
import '../../services/classification_provider.dart';
import '../../services/settings_service.dart';
import 'capture_providers.dart';

Future<void> showCaptureModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CaptureModalSheet(),
  );
}

class _CaptureModalSheet extends ConsumerStatefulWidget {
  const _CaptureModalSheet();

  @override
  ConsumerState<_CaptureModalSheet> createState() => _CaptureModalSheetState();
}

class _CaptureModalSheetState extends ConsumerState<_CaptureModalSheet> {
  final _controller = TextEditingController();
  final _stt = SpeechToText();
  bool _isListening = false;
  bool _sttAvailable = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _sttAvailable = await _stt.initialize();
    if (mounted) setState(() {});
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _stt.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    if (!_sttAvailable) return;
    setState(() => _isListening = true);
    await _stt.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(() => _controller.text = result.recognizedWords);
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
      },
      listenFor: const Duration(minutes: 2),
      pauseFor: const Duration(seconds: 4),
    );
    // Fires when STT auto-stops after pauseFor silence — reset waveform.
    if (mounted) setState(() => _isListening = false);
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _saving = true);

    final now = DateTime.now();
    final shouldClassify = SettingsService.aiEnabled;

    final noteId = await ref.read(noteDaoProvider).insertNote(
          NotesCompanion(
            content: Value(text),
            createdAt: Value(now),
            updatedAt: Value(now),
            aiSuggestionPending: Value(shouldClassify),
            isStarred: const Value(false),
          ),
        );

    if (mounted) Navigator.of(context).pop();

    // Fire-and-forget classification after sheet is dismissed.
    if (shouldClassify) {
      final inserted = await ref.read(noteDaoProvider).getNoteById(noteId);
      if (inserted != null) {
        triggerClassification(ref, inserted);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _stt.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg =
        isDark ? AppColors.darkSecondaryBackground : AppColors.secondaryBackground;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              const SizedBox(height: 8),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSeparator
                      : AppColors.separator,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // Text field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLines: null,
                  minLines: 4,
                  style: AppTypography.body.copyWith(
                    color: isDark ? AppColors.darkLabel : AppColors.label,
                  ),
                  decoration: InputDecoration(
                    hintText: 'What\'s on your mind?',
                    hintStyle:
                        AppTypography.body.copyWith(color: secondaryLabel),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),

              // Waveform (visible while listening)
              if (_isListening) ...[
                const SizedBox(height: 12),
                _Waveform(color: accentColor),
              ],

              const SizedBox(height: 16),

              // Action row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // Mic button
                    GestureDetector(
                      onTap: _sttAvailable ? _toggleListening : null,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _isListening
                              ? accentColor.withValues(alpha: 0.15)
                              : (isDark
                                  ? AppColors.darkTertiaryBackground
                                  : AppColors.tertiaryBackground),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isListening ? Icons.mic : Icons.mic_none_rounded,
                          color: _isListening ? accentColor : secondaryLabel,
                          size: 22,
                        ),
                      ),
                    ),
                    const Spacer(),

                    // Save button
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(80, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        textStyle: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _Waveform extends StatelessWidget {
  const _Waveform({required this.color});
  final Color color;

  static const _heights = [10.0, 18.0, 8.0, 20.0, 12.0];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(_heights.length, (i) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3 / 2),
            child: _Bar(
              color: color,
              maxHeight: _heights[i],
              delay: (i * 80).ms,
            ),
          );
        }),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.color,
    required this.maxHeight,
    required this.delay,
  });

  final Color color;
  final double maxHeight;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Container(width: 3, height: maxHeight, color: color)
        .animate(
          delay: delay,
          onPlay: (c) => c.repeat(reverse: true),
        )
        .scaleY(
          begin: 0.3,
          end: 1.0,
          duration: 400.ms,
          curve: Curves.easeInOut,
          alignment: Alignment.center,
        );
  }
}
