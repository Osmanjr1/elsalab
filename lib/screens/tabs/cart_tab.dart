import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_toast.dart';
import '../../data/models.dart';
import '../../data/static_data.dart';
import '../../state/app_state.dart';
import '../../widgets/art_painters.dart';
import '../../widgets/common.dart';

class CartTab extends StatelessWidget {
  const CartTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final count = state.cartCount;

    Widget body;
    if (count == 0 && state.placed) {
      body = _placed(state);
    } else if (count == 0) {
      body = _empty(state);
    } else {
      body = _list(state);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Text(
                  'سلة المشتريات',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '$count قطعة',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          body,
        ],
      ),
    );
  }

  // ---------- تم الطلب ----------
  Widget _placed(AppState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          EntryAnimation(
            style: EntryStyle.pop,
            child: Container(
              width: 92 + 24,
              height: 92 + 24,
              decoration: const BoxDecoration(color: AppColors.light, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 48),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('تم استلام طلبك', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(
            'الصيدلي هيراجع الطلب ويتواصل معاك لتأكيد التوصيل',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.muted, height: 1.6),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'متابعة التسوق',
            height: 50,
            radius: 16,
            fontSize: 15,
            shadow: false,
            expand: false,
            onTap: state.continueShopping,
          ),
        ],
      ),
    );
  }

  // ---------- السلة فاضية ----------
  Widget _empty(AppState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 50),
      child: Column(
        children: [
          Floating(
            period: const Duration(milliseconds: 3000),
            child: Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(color: AppColors.light, shape: BoxShape.circle),
              child: const Icon(Icons.shopping_cart_outlined, size: 50, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 20),
          const Text('السلة فاضية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const Text(
            'ضيف منتجاتك من الرئيسية وهتلاقيها هنا',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.muted),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'تصفح المنتجات',
            height: 48,
            radius: 16,
            fontSize: 15,
            shadow: false,
            expand: false,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            onTap: () => state.setTab(AppTab.home),
          ),
        ],
      ),
    );
  }

  // ---------- قائمة المنتجات ----------
  Widget _list(AppState state) {
    final remaining = AppState.freeDeliveryAt - state.subtotal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in state.cartProducts) ...[
          _CartItem(key: ValueKey(p.id), product: p, state: state),
          const SizedBox(height: 12),
        ],
        if (state.subtotal > 0 && remaining > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.light,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_shipping_outlined, size: 20, color: AppColors.primaryDark),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ضيف بـ ${StaticData.money(remaining)} كمان والتوصيل يبقى مجاني',
                    style: const TextStyle(fontSize: 13, color: AppColors.primaryDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _SummaryRow(label: 'المجموع', value: StaticData.money(state.subtotal)),
              const SizedBox(height: 10),
              _SummaryRow(
                label: 'التوصيل',
                value: state.delivery == 0 ? 'مجاني' : StaticData.money(state.delivery),
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFE8F0F6)),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    child: Text('الإجمالي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                  Text(
                    StaticData.money(state.total),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'تأكيد الطلب', onTap: state.checkout),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.muted))),
        Text(value, style: const TextStyle(fontSize: 14, color: AppColors.ink)),
      ],
    );
  }
}

class _CartItem extends StatelessWidget {
  const _CartItem({super.key, required this.product, required this.state});

  final Product product;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final qty = state.qtyOf(p.id);
    return EntryAnimation(
      duration: const Duration(milliseconds: 350),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 74,
              height: 74,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.bg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ProductArt(kind: p.kind, color: p.fg, size: 46),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.35),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Pressable(
                        semanticLabel: 'حذف من السلة',
                        onTap: () {
                          state.remove(p.id);
                          AppToast.show('اتشال من السلة');
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.dangerBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            StaticData.money(p.price * qty),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      QtyStepper(
                        qty: qty,
                        compact: false,
                        onInc: () => state.add(p.id),
                        onDec: () => state.dec(p.id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
