import 'package:flutter/material.dart';

import 'app_colors.dart';

/// مفتاح الـ Navigator الرئيسي (لو احتجت تتنقل من غير context).
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// توست صغير تحت الشاشة زي اللي في التصميم.
/// بيتعرض فوق كل الشاشات عن طريق [ToastHost] اللي في MaterialApp.builder.
class AppToast {
  AppToast._();

  static final ValueNotifier<_ToastData?> _current = ValueNotifier<_ToastData?>(
    null,
  );
  static int _seq = 0;

  static void show(String message) {
    _current.value = _ToastData(++_seq, message);
  }

  static void _done(int id) {
    if (_current.value?.id == id) _current.value = null;
  }
}

class _ToastData {
  const _ToastData(this.id, this.message);

  final int id;
  final String message;
}

/// بيتحط فوق الـ Navigator ويعرض التوست الحالي.
class ToastHost extends StatelessWidget {
  const ToastHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        ValueListenableBuilder<_ToastData?>(
          valueListenable: AppToast._current,
          builder: (context, data, _) => data == null
              ? const SizedBox.shrink()
              : _ToastView(
                  key: ValueKey(data.id),
                  message: data.message,
                  onDone: () => AppToast._done(data.id),
                ),
        ),
      ],
    );
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({super.key, required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _opacity(double t) {
    if (t < 0.12) return t / 0.12;
    if (t > 0.85) return ((1 - t) / 0.15).clamp(0.0, 1.0);
    return 1;
  }

  double _dy(double t) {
    if (t < 0.12) return 12 * (1 - t / 0.12);
    if (t > 0.85) return 6 * ((t - 0.85) / 0.15);
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Positioned(
      left: 24,
      right: 24,
      bottom: 100 + bottomInset,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) => Opacity(
              opacity: _opacity(_c.value),
              child: Transform.translate(
                offset: Offset(0, _dy(_c.value)),
                child: child,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'ReadexPro',
                    fontFamilyFallback: ['ReadexProLatin'],
                    color: Colors.white,
                    fontSize: 14,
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
