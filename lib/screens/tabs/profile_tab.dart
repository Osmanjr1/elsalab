import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_toast.dart';
import '../../core/routes.dart';
import '../../state/app_state.dart';
import '../../widgets/art_painters.dart';
import '../../widgets/common.dart';
import '../login_screen.dart';
import '../directory_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _logout(BuildContext context, AppState state) {
    state.logout();
    Navigator.of(context).pushAndRemoveUntil(
      fadeRoute<void>(const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final phone = state.phone.isEmpty ? 'زائر' : state.phone;
    void soon() => AppToast.show('قريبًا');

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---------- الهيدر ----------
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(36),
            ),
            child: Container(
              color: AppColors.light,
              child: Stack(
                children: [
                  const Positioned(
                    top: -100,
                    right: -60,
                    child: Blob(size: 200, color: AppColors.light2),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 26),
                    child: Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: AppColors.avatarBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: .2),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const ClipOval(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: AvatarArt(size: 88),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          state.userName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phone,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.sub,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _Stat(value: state.orders, label: 'مراجعاتي'),
                            const SizedBox(width: 10),
                            _Stat(value: state.favCount, label: 'المفضلة'),
                            const SizedBox(width: 10),
                            _Stat(value: state.cartCount, label: 'في القائمة'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // ---------- القايمة ----------
          _Card(
            children: [
              _MenuRow(
                icon: Icons.favorite_border,
                label: 'المفضلة',
                onTap: state.showFavorites,
              ),
              _MenuRow(
                icon: Icons.local_pharmacy_outlined,
                label: 'دليل الصيدليات والمستشفيات',
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const DirectoryScreen()),
                ),
              ),
              _MenuRow(
                icon: Icons.location_on_outlined,
                label: 'عناويني',
                onTap: soon,
              ),
              _MenuRow(
                icon: Icons.description_outlined,
                label: 'الروشتات المحفوظة',
                onTap: soon,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // ---------- الإعدادات ----------
          _Card(
            children: [
              _SwitchRow(
                icon: Icons.alarm_rounded,
                label: 'تذكير بمواعيد الدواء',
                value: state.remind,
                onTap: state.toggleRemind,
              ),
              _SwitchRow(
                icon: Icons.notifications_none_rounded,
                label: 'الإشعارات والعروض',
                value: state.notif,
                onTap: state.toggleNotif,
              ),
              _MenuRow(
                icon: Icons.language_rounded,
                label: 'اللغة',
                value: 'العربية',
                onTap: soon,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // ---------- تسجيل الخروج ----------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Pressable(
              onTap: () => _logout(context, state),
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFF5C9C5),
                    width: 1.5,
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 20,
                      color: AppColors.danger,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i != children.length - 1) {
        rows.add(
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
        );
      }
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: rows),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: AppColors.light,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, size: 20, color: AppColors.primary),
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              _IconBox(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 15)),
              ),
              if (value != null) ...[
                Text(
                  value!,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(width: 4),
              ],
              const Icon(
                Icons.chevron_left_rounded,
                size: 22,
                color: AppColors.chevron,
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _IconBox(icon),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          AppSwitch(value: value, onTap: onTap, label: label),
        ],
      ),
    );
  }
}
