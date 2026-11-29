import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_toast.dart';
import '../data/models.dart';
import '../data/static_data.dart';
import '../state/app_state.dart';
import 'art_painters.dart';
import 'common.dart';

/// كارت المنتج في الرئيسية.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = product;
    final qty = state.qtyOf(p.id);
    final fav = state.isFav(p.id);

    return EntryAnimation(
      duration: const Duration(milliseconds: 400),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 112,
              decoration: BoxDecoration(
                color: p.bg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ProductArt(kind: p.kind, color: p.fg, size: 66),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Pressable(
                      semanticLabel: fav ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                      onTap: () => state.toggleFav(p.id),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (child, a) =>
                              ScaleTransition(scale: a, child: child),
                          child: Icon(
                            fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            key: ValueKey(fav),
                            size: 19,
                            color: fav ? AppColors.pink : AppColors.muted2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 38),
                    child: Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.35),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 2),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        StaticData.money(p.price),
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: qty == 0
                        ? Pressable(
                            key: const ValueKey('add'),
                            semanticLabel: 'أضف للسلة',
                            onTap: () {
                              if (state.add(p.id)) AppToast.show('اتضاف للسلة');
                            },
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
                            ),
                          )
                        : QtyStepper(
                            key: const ValueKey('stepper'),
                            qty: qty,
                            onInc: () => state.add(p.id),
                            onDec: () => state.dec(p.id),
                          ),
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
