import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/classification_provider.dart';
import '../../services/settings_service.dart';

class ApiKeyScreen extends ConsumerStatefulWidget {
  const ApiKeyScreen({super.key});

  @override
  ConsumerState<ApiKeyScreen> createState() => _ApiKeyScreenState();
}

class _ApiKeyScreenState extends ConsumerState<ApiKeyScreen> {
  final _ctrl = TextEditingController();
  String? _currentMasked;
  String? _fieldError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentKey();
  }

  Future<void> _loadCurrentKey() async {
    final key = await SettingsService.getApiKey();
    if (!mounted) return;
    setState(() {
      _currentMasked = (key != null && key.length > 4)
          ? 'sk-ant-••••••••••••${key.substring(key.length - 4)}'
          : null;
    });
  }

  Future<void> _copyKey() async {
    final key = await SettingsService.getApiKey();
    if (key == null) return;
    await Clipboard.setData(ClipboardData(text: key));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API key copied')),
      );
    }
  }

  Future<void> _clearKey() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear API Key?'),
        content: const Text('This will disable AI classification.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Clear',
              style: TextStyle(
                color: isDark
                    ? AppColors.darkDestructive
                    : AppColors.destructive,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await SettingsService.clearApiKey();
    await SettingsService.setAiEnabled(false);
    ref.read(aiEnabledProvider.notifier).state = false;
    if (mounted) setState(() => _currentMasked = null);
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _ctrl.text = data!.text!.trim();
      _ctrl.selection =
          TextSelection.collapsed(offset: _ctrl.text.length);
      setState(() => _fieldError = null);
    }
  }

  Future<void> _save() async {
    final key = _ctrl.text.trim();
    if (!key.startsWith('sk-ant-')) {
      setState(() => _fieldError =
          "Doesn't look like an Anthropic key. Check and try again.");
      return;
    }
    setState(() {
      _saving = true;
      _fieldError = null;
    });
    await SettingsService.setApiKey(key);
    if (!mounted) return;
    _ctrl.clear();
    await _loadCurrentKey();
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API key saved')),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;
    final secondaryBg = isDark
        ? AppColors.darkSecondaryBackground
        : AppColors.secondaryBackground;
    final labelColor = isDark ? AppColors.darkLabel : AppColors.label;
    final secondaryLabel =
        isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
    final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
    final destructiveColor =
        isDark ? AppColors.darkDestructive : AppColors.destructive;
    final separatorColor =
        isDark ? AppColors.darkSeparator : AppColors.separator;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        title: Text('API Key',
            style: AppTypography.title.copyWith(color: labelColor)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Current key
          if (_currentMasked != null) ...[
            Text(
              'Current key',
              style: AppTypography.caption.copyWith(color: secondaryLabel),
            ),
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: secondaryBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: separatorColor, width: 0.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _currentMasked!,
                      style: AppTypography.body
                          .copyWith(color: labelColor, fontSize: 15),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.copy_rounded,
                        size: 18, color: accentColor),
                    tooltip: 'Copy',
                    onPressed: _copyKey,
                    constraints: const BoxConstraints(
                        minWidth: 36, minHeight: 36),
                    padding: EdgeInsets.zero,
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded,
                        size: 18, color: destructiveColor),
                    tooltip: 'Clear',
                    onPressed: _clearKey,
                    constraints: const BoxConstraints(
                        minWidth: 36, minHeight: 36),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // New key entry
          Text(
            'New key',
            style: AppTypography.caption.copyWith(color: secondaryLabel),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: secondaryBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _fieldError != null ? destructiveColor : separatorColor,
                width: _fieldError != null ? 1.5 : 0.5,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    obscureText: true,
                    style:
                        AppTypography.body.copyWith(color: labelColor),
                    decoration: InputDecoration(
                      hintText: 'sk-ant-...',
                      hintStyle: AppTypography.body
                          .copyWith(color: secondaryLabel),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                    ),
                    onChanged: (_) => setState(() => _fieldError = null),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.content_paste_rounded,
                      size: 18, color: accentColor),
                  tooltip: 'Paste',
                  onPressed: _pasteFromClipboard,
                  constraints:
                      const BoxConstraints(minWidth: 44, minHeight: 44),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          if (_fieldError != null) ...[
            const SizedBox(height: 6),
            Text(
              _fieldError!,
              style: AppTypography.caption
                  .copyWith(color: destructiveColor),
            ),
          ],
          const SizedBox(height: 16),
          ValueListenableBuilder(
            valueListenable: _ctrl,
            builder: (_, value, __) {
              final enabled = value.text.trim().isNotEmpty && !_saving;
              return FilledButton(
                onPressed: enabled ? _save : null,
                style: FilledButton.styleFrom(
                  backgroundColor: accentColor,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Save New Key',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600)),
              );
            },
          ),
          const SizedBox(height: 32),
          Text(
            'Your key is stored securely on this device and never shared.',
            style:
                AppTypography.caption.copyWith(color: secondaryLabel),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Center(
            child: GestureDetector(
              onTap: () {},
              child: Text(
                'console.anthropic.com',
                style: AppTypography.caption
                    .copyWith(color: accentColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
