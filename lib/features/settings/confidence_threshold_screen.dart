import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/classification_provider.dart';
import '../../services/settings_service.dart';

class ConfidenceThresholdScreen extends ConsumerStatefulWidget {
  const ConfidenceThresholdScreen({super.key});

  @override
  ConsumerState<ConfidenceThresholdScreen> createState() =>
      _ConfidenceThresholdScreenState();
}

class _ConfidenceThresholdScreenState
    extends ConsumerState<ConfidenceThresholdScreen> {
  late double _localValue;

  @override
  void initState() {
    super.initState();
    _localValue = SettingsService.confidenceThreshold;
  }

  Future<void> _applyThreshold(double value) async {
    ref.read(confidenceThresholdProvider.notifier).state = value;
    await SettingsService.setConfidenceThreshold(value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        title: Text('Confidence Threshold',
            style: AppTypography.title.copyWith(color: labelColor)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Text(
              '${(_localValue * 100).round()}%',
              style: AppTypography.largeTitle.copyWith(color: accentColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Auto-sort above this confidence',
              style:
                  AppTypography.caption.copyWith(color: secondaryLabel),
            ),
            const SizedBox(height: 32),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: accentColor,
                thumbColor: accentColor,
                inactiveTrackColor: accentColor.withValues(alpha: 0.2),
                overlayColor: accentColor.withValues(alpha: 0.12),
              ),
              child: Slider(
                value: _localValue,
                min: 0.50,
                max: 0.95,
                divisions: 9,
                onChanged: (v) => setState(() => _localValue = v),
                onChangeEnd: _applyThreshold,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('50%',
                    style: AppTypography.caption
                        .copyWith(color: secondaryLabel)),
                Text('95%',
                    style: AppTypography.caption
                        .copyWith(color: secondaryLabel)),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              "Below this threshold, notes show 'Help me sort this' for your review.",
              style: AppTypography.body.copyWith(color: secondaryLabel),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            TextButton(
              onPressed: () async {
                setState(() => _localValue = 0.80);
                await _applyThreshold(0.80);
              },
              child: Text(
                'Reset to Default (80%)',
                style: AppTypography.body.copyWith(color: secondaryLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
