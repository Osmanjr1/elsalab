import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/app_colors.dart';
import '../core/routes.dart';
import '../widgets/art_painters.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _t = 0; // الوقت بالثواني من أول ما الشاشة فتحت
  bool _left = false;

  static const double _autoNext = 3.6;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      setState(() => _t = elapsed.inMicroseconds / 1e6);
      if (_t >= _autoNext) _goNext();
    })..start();
  }

  void _goNext() {
    if (_left) return;
    _left = true;
    _ticker.stop();
    Navigator.of(context).pushReplacement(fadeRoute<void>(const LoginScreen()));
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  // ---------- helpers للأنيميشن ----------
  double _cycle(double period, [double delay = 0]) {
    final x = (_t - delay) / period;
    return x - x.floorToDouble();
  }

  /// قيمة بتطلع وتنزل بنعومة من 0 لـ 1 ولـ 0.
  double _wave(double period, [double delay = 0]) =>
      (1 - math.cos(2 * math.pi * _cycle(period, delay))) / 2;

  double _entry(double delay, double duration) =>
      Curves.ease.transform(((_t - delay) / duration).clamp(0.0, 1.0));

  Widget _ring(double delay) {
    final p = Curves.easeOut.transform(_cycle(2.6, delay));
    return Positioned(
      left: 60,
      top: 60,
      width: 160,
      height: 160,
      child: Opacity(
        opacity: (0.7 * (1 - p)).clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.85 + 0.9 * p,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.sky, width: 2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _art() {
    final spinSlow = _cycle(24) * 2 * math.pi;
    final orbit = _cycle(7) * 2 * math.pi;
    final orbitRev = -_cycle(11) * 2 * math.pi;
    final pulse = 1 + 0.07 * _wave(2.6);

    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _ring(0),
          _ring(1.3),
          // الدايرة المتقطعة
          Positioned(
            left: 18,
            top: 18,
            width: 244,
            height: 244,
            child: Transform.rotate(
              angle: spinSlow,
              child: const CustomPaint(painter: DashedCirclePainter()),
            ),
          ),
          // الكبسولة اللي بتلف
          Positioned(
            left: 18,
            top: 18,
            width: 244,
            height: 244,
            child: Transform.rotate(
              angle: orbit,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: -13,
                    left: 122 - 26,
                    child: Transform.rotate(
                      angle: -20 * math.pi / 180,
                      child: const CapsuleArt(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // النقطة اللي بتلف عكس
          Positioned(
            left: 18,
            top: 18,
            width: 244,
            height: 244,
            child: Transform.rotate(
              angle: orbitRev,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    bottom: -9,
                    left: 122 - 9,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.sky3, width: 4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // اللوجو في النص
          Positioned(
            left: 70,
            top: 70,
            width: 140,
            height: 140,
            child: Transform.scale(
              scale: pulse,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: .20),
                      blurRadius: 44,
                      offset: const Offset(0, 22),
                    ),
                  ],
                ),
                child: const LogoMark(size: 74),
              ),
            ),
          ),
          // عناصر طايرة
          Positioned(
            top: 6,
            right: 4,
            child: Transform.translate(
              offset: Offset(0, -14 * _wave(3.2)),
              child: const PillArt(size: 38),
            ),
          ),
          Positioned(
            bottom: 14,
            left: 0,
            child: Transform.translate(
              offset: Offset(0, 10 * _wave(3.8)),
              child: Transform.rotate(
                angle: (-12 + 20 * _wave(3.8)) * math.pi / 180,
                child: const MiniBottleArt(width: 40),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 12,
            child: Transform.translate(
              offset: Offset(0, -14 * _wave(2.6, .4)),
              child: const Blob(size: 14, color: AppColors.sky),
            ),
          ),
          Positioned(
            bottom: 40,
            right: 18,
            child: Transform.translate(
              offset: Offset(0, -14 * _wave(3, 1)),
              child: const Blob(size: 10, color: AppColors.primary),
            ),
          ),
          Positioned(
            top: 120,
            right: -6,
            child: Transform.translate(
              offset: Offset(0, -14 * _wave(3.4, .8)),
              child: const PlusArt(size: 22),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.of(context).padding.top;
    final title = _entry(.25, .8);
    final subtitle = _entry(.5, .8);
    final bar = Curves.ease.transform((_t / 3.4).clamp(0.0, 1.0));

    return Scaffold(
      backgroundColor: AppColors.splashBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            top: -190,
            right: -150,
            child: Blob(size: 440, color: Color(0xFFD3ECFB)),
          ),
          const Positioned(
            bottom: -130,
            left: -130,
            child: Blob(size: 320, color: Color(0xFFD9EFFC)),
          ),

          Center(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _art(),
                  const SizedBox(height: 6),
                  CustomPaint(
                    size: const Size(220, 40),
                    painter: HeartbeatPainter(_cycle(2.6)),
                  ),
                  const SizedBox(height: 10),
                  Opacity(
                    opacity: title,
                    child: Transform.translate(
                      offset: Offset(0, 18 * (1 - title)),
                      child: const Text(
                        'صيدلية السلاب',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: subtitle,
                    child: Transform.translate(
                      offset: Offset(0, 18 * (1 - subtitle)),
                      child: const Text(
                        'صحتك أقرب ليك… دواك لحد باب البيت',
                        style: TextStyle(fontSize: 16, color: AppColors.sub),
                      ),
                    ),
                  ),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),

          // شريط التحميل
          Positioned(
            bottom: 64,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 160,
                  height: 6,
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC7E4F6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Container(
                    width: 160 * bar,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'جاري التحميل…',
                  style: TextStyle(fontSize: 13, color: AppColors.sub),
                ),
              ],
            ),
          ),

          // زرار تخطي
          Positioned(
            top: safeTop + 16,
            left: 20,
            child: Pressable(
              onTap: _goNext,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: .12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text(
                  'تخطي',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
