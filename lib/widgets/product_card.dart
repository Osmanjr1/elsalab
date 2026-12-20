import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_toast.dart';
import '../data/models.dart';
import '../data/static_data.dart';
import '../screens/product_details_screen.dart';
import '../state/app_state.dart';
import 'catalog_media.dart';
import 'common.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = product;
    final qty = state.qtyOf(p.id);
    final fav = state.isFav(p.id);
    void details() => Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: p)),
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Material(
                  color: const Color(0xFFF7FAFC),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: details,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: CatalogImage(path: p.image),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  left: 4,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: IconButton(
                      constraints: const BoxConstraints.tightFor(
                        width: 40,
                        height: 40,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: fav ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                      onPressed: () => state.toggleFav(p.id),
                      icon: Icon(
                        fav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 20,
                        color: fav ? AppColors.pink : AppColors.muted2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: details,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 42,
                  child: Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
                Text(
                  p.sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 4),
                AvailabilityLabel(product: p),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            StaticData.money(p.price),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 38,
            child: !p.available
                ? OutlinedButton(
                    onPressed: details,
                    child: const Text(
                      'التفاصيل',
                      style: TextStyle(fontSize: 12),
                    ),
                  )
                : qty > 0
                ? Center(
                    child: QtyStepper(
                      qty: qty,
                      onInc: () => state.add(p.id),
                      onDec: () => state.dec(p.id),
                    ),
                  )
                : FilledButton.icon(
                    onPressed: () {
                      if (state.add(p.id)) {
                        AppToast.show('تمت الإضافة للقائمة المحلية');
                      }
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text(
                      'أضف للقائمة',
                      maxLines: 1,
                      style: TextStyle(fontSize: 11),
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: AppColors.primary,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
