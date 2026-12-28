import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../theme/app_theme.dart';

enum OptionVisualState {
  idle,
  correct,
  wrong,
  muted,
}

/// Interactive animated multiple-choice answer option card (A, B, C, D).
class OptionCard extends StatefulWidget {
  const OptionCard({
    super.key,
    required this.index,
    required this.text,
    required this.state,
    required this.enabled,
    required this.onTap,
  });

  final int index;
  final String text;
  final OptionVisualState state;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<OptionCard> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final label = Question.optionLabel(widget.index);

    Color backgroundColor = AppColors.surface;
    Color borderColor = _isHovered && widget.enabled
        ? AppColors.royalBlue.withValues(alpha: 0.55)
        : AppColors.border;
    Color badgeBg = _isHovered && widget.enabled
        ? AppColors.blueTint
        : AppColors.surfaceMuted;
    Color badgeText = _isHovered && widget.enabled
        ? AppColors.royalBlue
        : AppColors.textSecondary;
    Color textColor = AppColors.textPrimary;
    double borderWidth = _isHovered && widget.enabled ? 1.6 : 1.2;
    Widget? trailingIcon;
    double opacity = 1.0;

    switch (widget.state) {
      case OptionVisualState.correct:
        backgroundColor = AppColors.correctSurface;
        borderColor = AppColors.correctBright;
        borderWidth = 1.9;
        badgeBg = AppColors.correct;
        badgeText = Colors.white;
        textColor = const Color(0xFF14532D);
        trailingIcon = const _FeedbackIconPop(
          key: ValueKey('correct'),
          icon: Icons.check_circle_rounded,
          color: AppColors.correct,
        );
        break;
      case OptionVisualState.wrong:
        backgroundColor = AppColors.wrongSurface;
        borderColor = AppColors.wrongBorder;
        borderWidth = 1.9;
        badgeBg = AppColors.wrongSoft;
        badgeText = Colors.white;
        textColor = const Color(0xFF7F1D1D);
        trailingIcon = const _FeedbackIconPop(
          key: ValueKey('wrong'),
          icon: Icons.cancel_rounded,
          color: AppColors.wrongSoft,
        );
        break;
      case OptionVisualState.muted:
        backgroundColor = AppColors.surface.withValues(alpha: 0.72);
        borderColor = AppColors.border.withValues(alpha: 0.8);
        badgeBg = AppColors.surfaceMuted;
        badgeText = AppColors.textTertiary;
        textColor = AppColors.textSecondary;
        opacity = 0.65;
        break;
      case OptionVisualState.idle:
        break;
    }

    final targetScale = _isPressed && widget.enabled
        ? 0.98
        : widget.state == OptionVisualState.correct ||
                widget.state == OptionVisualState.wrong
            ? 1.008
            : _isHovered && widget.enabled
                ? 1.005
                : 1.0;

    return Semantics(
      button: widget.enabled,
      selected: widget.state == OptionVisualState.correct ||
          widget.state == OptionVisualState.wrong,
      label: 'Option $label: ${widget.text}',
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: (_) {
          if (widget.enabled) setState(() => _isHovered = true);
        },
        onExit: (_) {
          if (_isHovered || _isPressed) {
            setState(() {
              _isHovered = false;
              _isPressed = false;
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            if (widget.enabled) setState(() => _isPressed = true);
          },
          onTapUp: (_) {
            if (_isPressed) setState(() => _isPressed = false);
          },
          onTapCancel: () {
            if (_isPressed) setState(() => _isPressed = false);
          },
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedOpacity(
            opacity: opacity,
            duration: const Duration(milliseconds: 240),
            child: AnimatedScale(
              scale: targetScale,
              duration: Duration(milliseconds: _isPressed ? 90 : 220),
              curve: _isPressed ? Curves.easeOut : Curves.easeOutBack,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: borderColor, width: borderWidth),
                  boxShadow: widget.state == OptionVisualState.correct
                      ? AppShadows.soft(color: AppColors.correct, opacity: 0.14)
                      : widget.state == OptionVisualState.wrong
                          ? AppShadows.soft(color: AppColors.wrongSoft, opacity: 0.12)
                          : _isHovered && widget.enabled
                              ? AppShadows.soft(
                                  color: AppColors.royalBlue,
                                  opacity: 0.08,
                                )
                              : AppShadows.soft(opacity: 0.03),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(11),
                        border: widget.state == OptionVisualState.idle
                            ? Border.all(
                                color: _isHovered && widget.enabled
                                    ? AppColors.blueBorder
                                    : AppColors.border,
                              )
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: badgeText,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        widget.text,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: widget.state == OptionVisualState.correct ||
                                  widget.state == OptionVisualState.wrong
                              ? FontWeight.w600
                              : FontWeight.w500,
                          height: 1.38,
                        ),
                      ),
                    ),
                    if (trailingIcon != null) ...[
                      const SizedBox(width: 10),
                      trailingIcon,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scales the feedback check/cancel icon in with a snappy spring curve.
class _FeedbackIconPop extends StatelessWidget {
  const _FeedbackIconPop({
    super.key,
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.25, end: 1.0),
      duration: const Duration(milliseconds: 340),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Icon(icon, color: color, size: 24),
    );
  }
}
