import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_colors.dart';

// ===================================================================
// زرار بيصغر شوية لما تدوس عليه (زي .sl-press في التصميم)
// ===================================================================
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

// ===================================================================
// زرار أساسي أزرق
// ===================================================================
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.height = 56,
    this.radius = 18,
    this.fontSize = 17,
    this.loading = false,
    this.shadow = true,
    this.expand = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 26),
  });

  final String label;
  final VoidCallback onTap;
  final double height;
  final double radius;
  final double fontSize;
  final bool loading;
  final bool shadow;
  final bool expand;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: height,
        width: expand ? double.infinity : null,
        padding: padding,
        alignment: expand ? Alignment.center : null,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: shadow
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: .28),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading) ...[
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                  backgroundColor: Color(0x66FFFFFF),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================================================================
// حقل إدخال بالشكل اللي في التصميم (بيتلوّن لما تركّز عليه)
// ===================================================================
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.icon,
    this.controller,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.height = 54,
    this.radius = 16,
    this.fill = AppColors.fieldBg,
    this.borderColor = AppColors.fieldBorder,
    this.fontSize = 16,
  });

  final IconData icon;
  final TextEditingController? controller;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;
  final double height;
  final double radius;
  final Color fill;
  final Color borderColor;
  final double fontSize;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _focused = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: widget.height,
      padding: EdgeInsetsDirectional.only(
        start: 16,
        end: widget.trailing != null ? 6 : 16,
      ),
      decoration: BoxDecoration(
        color: widget.fill,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(
          color: _focused ? AppColors.primary : widget.borderColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: _focused ? .14 : 0),
            spreadRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(widget.icon, size: 20, color: AppColors.muted2),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              obscureText: widget.obscure,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              cursorColor: AppColors.primary,
              style: TextStyle(fontSize: widget.fontSize, color: AppColors.ink),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: TextStyle(
                  fontSize: widget.fontSize,
                  color: AppColors.hint,
                ),
              ),
            ),
          ),
          if (widget.trailing != null) widget.trailing!,
        ],
      ),
    );
  }
}

// ===================================================================
// أنيميشن دخول (يظهر من تحت / يكبر / يظهر تدريجي)
// ===================================================================
enum EntryStyle { fadeUp, pop, fade }

class EntryAnimation extends StatefulWidget {
  const EntryAnimation({
    super.key,
    required this.child,
    this.style = EntryStyle.fadeUp,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.offset = 18,
  });

  final Widget child;
  final EntryStyle style;
  final Duration delay;
  final Duration duration;
  final double offset;

  @override
  State<EntryAnimation> createState() => _EntryAnimationState();
}

class _EntryAnimationState extends State<EntryAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final v = _c.value;
        switch (widget.style) {
          case EntryStyle.fadeUp:
            final e = Curves.ease.transform(v);
            return Opacity(
              opacity: e,
              child: Transform.translate(
                offset: Offset(0, widget.offset * (1 - e)),
                child: child,
              ),
            );
          case EntryStyle.pop:
            final s = Curves.easeOutBack.transform(v);
            return Transform.scale(scale: s, child: child);
          case EntryStyle.fade:
            return Opacity(opacity: Curves.ease.transform(v), child: child);
        }
      },
    );
  }
}

// ===================================================================
// عنصر بيطفو لفوق وتحت باستمرار
// ===================================================================
class Floating extends StatefulWidget {
  const Floating({
    super.key,
    required this.child,
    this.period = const Duration(milliseconds: 3000),
    this.amplitude = 14,
    this.phase = 0,
  });

  final Widget child;
  final Duration period;
  final double amplitude;

  /// إزاحة البداية (0..1) عشان العناصر متتحركش مع بعض.
  final double phase;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = (_c.value + widget.phase) % 1.0;
        final y = -widget.amplitude * (1 - math.cos(2 * math.pi * t)) / 2;
        return Transform.translate(offset: Offset(0, y), child: child);
      },
    );
  }
}

// ===================================================================
// سويتش بالشكل اللي في التصميم
// ===================================================================
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onTap,
    this.label,
  });

  final bool value;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 50,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? AppColors.primary : AppColors.switchOff,
                borderRadius: BorderRadius.circular(999),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x2E000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===================================================================
// عدّاد الكمية (+ رقم −)
// ===================================================================
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onInc,
    required this.onDec,
    this.compact = true,
  });

  final int qty;
  final VoidCallback onInc;
  final VoidCallback onDec;

  /// compact = الشكل اللي في كارت المنتج، غير كدا = الشكل اللي في السلة.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, VoidCallback onTap, String label) {
      return Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: compact ? 28 : 32,
            height: compact ? 34 : 32,
            alignment: Alignment.center,
            decoration: compact
                ? null
                : BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: compact ? AppColors.light : const Color(0xFFF1F7FB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.add_rounded, onInc, 'زيادة الكمية'),
          SizedBox(
            width: compact ? 16 : 26,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: compact ? AppColors.primary : AppColors.ink,
              ),
            ),
          ),
          btn(Icons.remove_rounded, onDec, 'تقليل الكمية'),
        ],
      ),
    );
  }
}

// ===================================================================
// دايرة زينة
// ===================================================================
class Blob extends StatelessWidget {
  const Blob({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}
