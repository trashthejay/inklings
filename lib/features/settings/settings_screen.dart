import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/classification_provider.dart';
import '../../services/settings_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _maskedKey;

  @override
  void initState() {
    super.initState();
    _loadMaskedKey();
  }

  Future<void> _loadMaskedKey() async {
    final key = await SettingsService.getApiKey();
    if (!mounted) return;
    setState(() {
      if (key != null && key.length > 4) {
        _maskedKey = 'sk-ant-••••${key.substring(key.length - 4)}';
      } else {
        _maskedKey = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final warningColor = isDark ? AppColors.darkWarning : AppColors.warning;
    final separatorColor =
        isDark ? AppColors.darkSeparator : AppColors.separator;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;

    final aiEnabled = ref.watch(aiEnabledProvider);
    final threshold = ref.watch(confidenceThresholdProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        title: Text('Settings',
            style: AppTypography.title.copyWith(color: labelColor)),
      ),
      body: ListView(
        children: [
          _SectionHeader(label: 'AI CLASSIFICATION', color: secondaryLabel),
          SwitchListTile(
            value: aiEnabled,
            activeColor: accentColor,
            title: Text('AI Classification',
                style: AppTypography.body.copyWith(color: labelColor)),
            subtitle: Text(
              aiEnabled
                  ? 'Sort notes automatically'
                  : "Notes won't be sorted automatically",
              style:
                  AppTypography.caption.copyWith(color: secondaryLabel),
            ),
            onChanged: (val) async {
              ref.read(aiEnabledProvider.notifier).state = val;
              await SettingsService.setAiEnabled(val);
            },
          ),
          Divider(color: separatorColor, height: 1, indent: 16),
          ListTile(
            title: Text('Anthropic API Key',
                style: AppTypography.body.copyWith(color: labelColor)),
            subtitle: Text(
              _maskedKey ?? 'Not configured',
              style: AppTypography.caption.copyWith(
                color: _maskedKey != null ? secondaryLabel : warningColor,
              ),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: secondaryLabel),
            onTap: () async {
              await context.push('/settings/api-key');
              _loadMaskedKey();
            },
          ),
          Divider(color: separatorColor, height: 1, indent: 16),
          ListTile(
            title: Text('Confidence Threshold',
                style: AppTypography.body.copyWith(color: labelColor)),
            subtitle: Text(
              'Auto-sort above ${(threshold * 100).round()}%',
              style: AppTypography.caption.copyWith(color: secondaryLabel),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: secondaryLabel),
            onTap: () => context.push('/settings/threshold'),
          ),
          const SizedBox(height: 24),
          _SectionHeader(label: 'ABOUT', color: secondaryLabel),
          ListTile(
            title: Text('Version',
                style: AppTypography.body.copyWith(color: labelColor)),
            trailing: Text('1.0.0',
                style:
                    AppTypography.body.copyWith(color: secondaryLabel)),
          ),
          Divider(color: separatorColor, height: 1, indent: 16),
          ListTile(
            title: Text('Privacy Policy',
                style: AppTypography.body.copyWith(color: labelColor)),
            trailing: Icon(Icons.chevron_right_rounded, color: secondaryLabel),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
