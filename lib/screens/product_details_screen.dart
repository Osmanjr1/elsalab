import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_toast.dart';
import '../data/models.dart';
import '../data/static_data.dart';
import '../state/app_state.dart';
import '../widgets/catalog_media.dart';
import '../widgets/common.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});
  final Product product;
  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late Future<ProductDetail?> _detail = AppScope.read(
    context,
  ).catalog.detailFor(widget.product.sourceId);

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المنتج'),
        actions: [
          IconButton(
            tooltip: 'المفضلة',
            onPressed: () => state.toggleFav(p.id),
            icon: Icon(
              state.isFav(p.id) ? Icons.favorite : Icons.favorite_border,
              color: state.isFav(p.id) ? AppColors.pink : AppColors.primary,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 230,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: CatalogImage(path: p.image),
          ),
          const SizedBox(height: 16),
          Text(
            p.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          if (p.nameEn != p.name)
            Text(p.nameEn, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 8),
          Text(p.category.name, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  StaticData.money(p.price),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Flexible(child: AvailabilityLabel(product: p)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'المصدر: ${p.sourceName}\nآخر تحقق في الملف: ${p.checked}',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          const Text(
            'السعر والتوفر حسب ملف المصدر، وليسا تأكيدًا لمخزون صيدلية أو سعر حالي. المعلومات العامة لا تغني عن مراجعة الصيدلي أو الطبيب.',
            style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.6),
          ),
          const SizedBox(height: 16),
          if (p.available)
            PrimaryButton(
              label: 'إضافة لقائمة الاستفسار',
              onTap: () {
                state.add(p.id);
                AppToast.show('تمت الإضافة للقائمة المحلية');
              },
            ),
          if (p.source.isNotEmpty)
            TextButton.icon(
              onPressed: () => openExternal(p.source),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('صفحة المصدر'),
            ),
          const Divider(height: 32),
          FutureBuilder<ProductDetail?>(
            future: _detail,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return TextButton(
                  onPressed: () => setState(() {
                    _detail = state.catalog.detailFor(p.sourceId);
                  }),
                  child: const Text('تعذر تحميل التفاصيل – إعادة المحاولة'),
                );
              }
              final detail = snapshot.data;
              if (detail == null ||
                  detail.summary.isEmpty && detail.ingredients.isEmpty) {
                return const Text('لا توجد تفاصيل إضافية في الملف.');
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (detail.summary.isNotEmpty) ...[
                    const Text(
                      'نبذة من المصدر',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(detail.summary, style: const TextStyle(height: 1.65)),
                    const SizedBox(height: 20),
                  ],
                  if (detail.ingredients.isNotEmpty) ...[
                    const Text(
                      'المكونات كما وردت بالمصدر',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      detail.ingredients,
                      style: const TextStyle(height: 1.65),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
