import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class InklingsCard extends StatefulWidget {
  const InklingsCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  State<InklingsCard> createState() => _InklingsCardState();
}

class _InklingsCardState extends State<InklingsCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final shadowColor =
        isDark ? const Color(0x33000000) : const Color(0x0F000000);
    final shadowBlur = isDark ? 12.0 : 8.0;
    final shadowOffset = isDark ? const Offset(0, 4) : const Offset(0, 2);

    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => _setPressed(true) : null,
      onTapUp: widget.onTap != null ? (_) => _setPressed(false) : null,
      onTapCancel: widget.onTap != null ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: 120.ms,
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: shadowBlur,
                offset: shadowOffset,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: widget.padding,
            child: widget.child,
          ),
        ),
      ),
    );
  }

  void _setPressed(bool value) {
    if (mounted) setState(() => _pressed = value);
  }
}
