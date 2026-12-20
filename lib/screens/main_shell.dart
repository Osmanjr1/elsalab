import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../state/app_state.dart';
import 'tabs/cart_tab.dart';
import 'tabs/categories_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/profile_tab.dart';

/// الشاشة الرئيسية بعد الدخول: التابات + البار اللي تحت.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    final Widget page = switch (state.tab) {
      AppTab.home => const HomeTab(),
      AppTab.cats => const CategoriesTab(),
      AppTab.cart => const CartTab(),
      AppTab.profile => const ProfileTab(),
    };

    return PopScope(
      canPop: state.tab == AppTab.home,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) state.setTab(AppTab.home);
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: KeyedSubtree(key: ValueKey(state.tab), child: page),
          ),
        ),
        bottomNavigationBar: _BottomNav(state: state),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 84 + bottomPad,
      padding: EdgeInsets.fromLTRB(10, 0, 10, 8 + bottomPad),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: .05),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            label: 'الرئيسية',
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            active: state.tab == AppTab.home,
            onTap: () => state.setTab(AppTab.home),
          ),
          _NavItem(
            label: 'الأقسام',
            icon: Icons.grid_view_outlined,
            activeIcon: Icons.grid_view_rounded,
            active: state.tab == AppTab.cats,
            onTap: () => state.setTab(AppTab.cats),
          ),
          _NavItem(
            label: 'القائمة',
            icon: Icons.shopping_cart_outlined,
            activeIcon: Icons.shopping_cart_rounded,
            active: state.tab == AppTab.cart,
            badge: state.cartCount,
            onTap: () => state.setTab(AppTab.cart),
          ),
          _NavItem(
            label: 'حسابي',
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            active: state.tab == AppTab.profile,
            onTap: () => state.setTab(AppTab.profile),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
    this.badge = 0,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool active;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.primary : AppColors.muted2;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 72,
          height: 70,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 56,
                    height: 32,
                    decoration: BoxDecoration(
                      color: active ? AppColors.light : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Icon(
                      active ? activeIcon : icon,
                      size: 22,
                      color: fg,
                    ),
                  ),
                  if (badge > 0)
                    Positioned(top: -4, left: 8, child: _Badge(count: badge)),
                ],
              ),
              const SizedBox(height: 4),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: fg,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(count),
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        constraints: const BoxConstraints(minWidth: 20),
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.pink,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}
