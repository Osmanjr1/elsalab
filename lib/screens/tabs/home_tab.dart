import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_toast.dart';
import '../../data/static_data.dart';
import '../../state/app_state.dart';
import '../../widgets/art_painters.dart';
import '../../widgets/common.dart';
import '../../widgets/product_card.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final TextEditingController _search =
      TextEditingController(text: AppScope.read(context).query);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _greeting => DateTime.now().hour < 12 ? 'صباح الخير' : 'مساء الخير';

  void _shopVitamins(AppState state) {
    _search.clear();
    state.query = '';
    state.pickCat('vit');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final products = state.filteredProducts;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 22, bottom: 28),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _pad(_header(state)),
          const SizedBox(height: 12),
          _pad(_location()),
          const SizedBox(height: 20),
          _pad(
            AppTextField(
              controller: _search,
              icon: Icons.search_rounded,
              hint: 'ابحث عن دواء أو منتج…',
              height: 52,
              radius: 18,
              fill: Colors.white,
              borderColor: const Color(0xFFE1ECF4),
              fontSize: 15,
              textInputAction: TextInputAction.search,
              onChanged: state.setQuery,
            ),
          ),
          const SizedBox(height: 20),
          _pad(_banner(state)),
          const SizedBox(height: 20),
          _pad(_rxCard()),
          const SizedBox(height: 20),
          _pad(_sectionHeader(
            'الأقسام',
            trailing: _TextAction('عرض الكل', () => state.setTab(AppTab.cats)),
          )),
          const SizedBox(height: 4),
          _chips(state),
          const SizedBox(height: 20),
          _pad(_sectionHeader(
            state.listTitle,
            trailing: Text(
              '${products.length} منتج',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          )),
          const SizedBox(height: 12),
          if (products.isEmpty) _noResults(),
          _pad(_grid(products.map((p) => ProductCard(key: ValueKey(p.id), product: p)).toList())),
        ],
      ),
    );
  }

  Widget _pad(Widget child) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: child);

  Widget _header(AppState state) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'حسابي',
          child: GestureDetector(
            onTap: () => state.setTab(AppTab.profile),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.avatarBg,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: .18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const ClipOval(child: AvatarArt(size: 46)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 2),
              Text(
                state.userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Pressable(
          semanticLabel: 'الإشعارات',
          onTap: () => AppToast.show('مفيش إشعارات جديدة'),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: .06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications_none_rounded, size: 24, color: AppColors.ink2),
                Positioned(
                  top: 11,
                  left: 12,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.pink,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _location() {
    return const Row(
      children: [
        Icon(Icons.location_on_outlined, size: 16, color: AppColors.muted),
        SizedBox(width: 6),
        Text('التوصيل إلى: ', style: TextStyle(fontSize: 13, color: AppColors.muted)),
        Flexible(
          child: Text(
            StaticData.deliveryAddress,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: AppColors.ink, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _banner(AppState state) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        constraints: const BoxConstraints(minHeight: 150),
        color: AppColors.primary,
        child: Stack(
          children: [
            const Positioned(left: -50, top: -40, child: Blob(size: 190, color: Color(0xFF1E8ED3))),
            const Positioned(left: 70, bottom: -40, child: Blob(size: 90, color: Color(0xFF2A9BE0))),
            const Positioned(
              left: 24,
              top: 30,
              child: Floating(
                period: Duration(milliseconds: 3200),
                child: MiniBottleArt(
                  width: 77,
                  cap: Colors.white,
                  body: Color(0xFFBEE3F8),
                  label: Colors.white,
                  cross: AppColors.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'عروض الأسبوع',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(
                    width: 200,
                    child: Text(
                      'خصم على الفيتامينات والمكملات',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Pressable(
                    onTap: () => _shopVitamins(state),
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'تسوّق الآن',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary),
                          ),
                        ],
                      ),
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

  Widget _rxCard() {
    return CustomPaint(
      foregroundPainter: const DashedRRectPainter(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.light,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.upload_file_outlined, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('عندك روشتة؟', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  SizedBox(height: 2),
                  Text(
                    'صوّرها وإحنا نجهّزلك الطلب',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            PrimaryButton(
              label: 'ارفع',
              height: 40,
              radius: 12,
              fontSize: 13,
              shadow: false,
              expand: false,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              onTap: () => AppToast.show('رفع الروشتة — قريبًا'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {required Widget trailing}) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        ),
        trailing,
      ],
    );
  }

  Widget _chips(AppState state) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: StaticData.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = StaticData.categories[i];
          final active = c.id == state.catId;
          return Pressable(
            onTap: () => state.pickCat(c.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.fieldBorder,
                  width: 1.5,
                ),
              ),
              child: Text(
                c.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: active ? Colors.white : AppColors.ink2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _noResults() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 30, horizontal: 10),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 40, color: AppColors.muted),
          SizedBox(height: 8),
          Text('مفيش نتائج للبحث ده', style: TextStyle(fontSize: 15, color: AppColors.muted)),
        ],
      ),
    );
  }

  Widget _grid(List<Widget> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [for (final item in items) SizedBox(key: item.key, width: w, child: item)],
        );
      },
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}
