import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_toast.dart';
import '../core/routes.dart';
import '../state/app_state.dart';
import '../widgets/art_painters.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _pw = TextEditingController();
  bool _showPw = false;
  bool _remember = true;
  bool _loading = false;
  String _err = '';
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _pw.dispose();
    super.dispose();
  }

  void _clearErr(String _) {
    if (_err.isNotEmpty) setState(() => _err = '');
  }

  void _login() {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    if (_phone.text.trim().isEmpty) {
      setState(() => _err = 'من فضلك اكتب رقم الموبايل أو البريد');
      return;
    }
    if (_pw.text.isEmpty) {
      setState(() => _err = 'من فضلك اكتب كلمة المرور');
      return;
    }
    setState(() {
      _err = '';
      _loading = true;
    });
    _timer = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      AppScope.read(context).login(_phone.text);
      Navigator.of(context).pushReplacement(fadeRoute<void>(const MainShell()));
      AppToast.show('أهلاً بيك في صيدلية السلاب');
    });
  }

  void _guest() {
    AppScope.read(context).login('');
    Navigator.of(context).pushReplacement(fadeRoute<void>(const MainShell()));
    AppToast.show('دخلت كزائر');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 270,
                child: _Header(),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 226),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EntryAnimation(
                      delay: const Duration(milliseconds: 100),
                      child: _card(),
                    ),
                    _signupRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: .08),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'تسجيل الدخول',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'أهلاً بيك تاني، ادخل بياناتك وكمّل طلبك',
            style: TextStyle(fontSize: 14, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          const _Label('رقم الموبايل أو البريد'),
          const SizedBox(height: 8),
          AppTextField(
            controller: _phone,
            icon: Icons.phone_outlined,
            hint: '01xxxxxxxxx',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: _clearErr,
          ),
          const SizedBox(height: 16),
          const _Label('كلمة المرور'),
          const SizedBox(height: 8),
          AppTextField(
            controller: _pw,
            icon: Icons.lock_outline_rounded,
            hint: '••••••••',
            obscure: !_showPw,
            textInputAction: TextInputAction.done,
            onChanged: _clearErr,
            onSubmitted: (_) => _login(),
            trailing: IconButton(
              onPressed: () => setState(() => _showPw = !_showPw),
              tooltip: _showPw ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور',
              icon: Icon(
                _showPw
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: _showPw ? AppColors.primary : AppColors.muted2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _remember = !_remember),
                child: SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: _remember,
                          onChanged: (v) =>
                              setState(() => _remember = v ?? false),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'تذكرني',
                        style: TextStyle(fontSize: 14, color: AppColors.ink2),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              _LinkButton(
                label: 'نسيت كلمة المرور؟',
                onTap: () => AppToast.show('هنبعتلك كود على موبايلك'),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: _err.isEmpty
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: EntryAnimation(
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.errorBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: AppColors.errorFg,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _err,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.errorFg,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: _loading ? 'جاري الدخول…' : 'دخول',
            loading: _loading,
            onTap: _login,
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: Divider(color: Color(0xFFE1ECF4), height: 1)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'أو',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
              Expanded(child: Divider(color: Color(0xFFE1ECF4), height: 1)),
            ],
          ),
          const SizedBox(height: 16),
          Pressable(
            onTap: _guest,
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFB9DCF2), width: 1.5),
              ),
              child: const Text(
                'الدخول كزائر',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signupRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'معندكش حساب؟',
            style: TextStyle(fontSize: 14, color: AppColors.muted),
          ),
          const SizedBox(width: 4),
          _LinkButton(
            label: 'أنشئ حساب جديد',
            bold: true,
            onTap: () => AppToast.show('شاشة إنشاء الحساب — قريبًا'),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(44)),
      child: Container(
        color: AppColors.light,
        child: Stack(
          children: [
            const Positioned(
              top: -90,
              left: -70,
              child: Blob(size: 220, color: AppColors.light2),
            ),
            const Positioned(
              bottom: -40,
              right: -30,
              child: Blob(size: 140, color: AppColors.light2),
            ),
            const Positioned(
              top: 46,
              right: 48,
              child: Floating(
                period: Duration(milliseconds: 3000),
                child: CapsuleArt(width: 44),
              ),
            ),
            const Positioned(
              top: 150,
              left: 44,
              child: Floating(
                period: Duration(milliseconds: 3600),
                phase: .17,
                child: PlusArt(size: 20, color: AppColors.sky),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EntryAnimation(
                      style: EntryStyle.pop,
                      child: Container(
                        width: 84,
                        height: 84,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: .18),
                              blurRadius: 30,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: const LogoMark(size: 46),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'صيدلية السلاب',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.ink2,
    ),
  );
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.label,
    required this.onTap,
    this.bold = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.primary,
              fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
