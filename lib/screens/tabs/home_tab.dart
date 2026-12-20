import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_toast.dart';
import '../../state/app_state.dart';
import '../../widgets/art_painters.dart';
import '../../widgets/common.dart';
import '../../widgets/product_card.dart';
import '../directory_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final TextEditingController _search = TextEditingController(
    text: AppScope.read(context).query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _greeting =>
      DateTime.now().hour < 12 ? 'صباح الخير' : 'مساء الخير';

  void _openDirectory() => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const DirectoryScreen()));

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final products = state.filteredProducts;
    final visible = products.take(state.visibleLimit).toList();
    if (_search.text != state.query) {
      _search.value = TextEditingValue(
        text: state.query,
        selection: TextSelection.collapsed(offset: state.query.length),
      );
    }

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 22),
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
                    hint: 'ابحث بالاسم أو القسم…',
                    height: 52,
                    radius: 18,
                    fill: Colors.white,
                    borderColor: const Color(0xFFE1ECF4),
                    fontSize: 15,
                    textInputAction: TextInputAction.search,
                    onChanged: state.setQuery,
                  ),
                ),
                const SizedBox(height: 18),
                _pad(_banner(state)),
                const SizedBox(height: 14),
                _pad(
                  OutlinedButton.icon(
                    onPressed: _openDirectory,
                    icon: const Icon(Icons.local_hospital_outlined),
                    label: const Text('دليل الصيدليات والمستشفيات'),
                  ),
                ),
                const SizedBox(height: 14),
                _pad(
                  _sectionHeader(
                    'الأقسام',
                    trailing: _TextAction(
                      'عرض الكل',
                      () => state.setTab(AppTab.cats),
                    ),
                  ),
                ),
                _chips(state),
                const SizedBox(height: 10),
                _pad(
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilterChip(
                        label: const Text('متاح لدى المصدر'),
                        selected: state.onlyAvailable,
                        onSelected: state.setAvailability,
                      ),
                      if (state.favoritesOnly)
                        InputChip(
                          label: const Text('المفضلة'),
                          onDeleted: state.clearFavoritesFilter,
                        )
                      else
                        ActionChip(
                          avatar: const Icon(Icons.favorite_border, size: 18),
                          label: const Text('المفضلة'),
                          onPressed: state.showFavorites,
                        ),
                      PopupMenuButton<String>(
                        tooltip: 'ترتيب المنتجات',
                        initialValue: state.sort,
                        onSelected: state.setSort,
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'default',
                            child: Text('ترتيب المصدر'),
                          ),
                          PopupMenuItem(
                            value: 'priceAsc',
                            child: Text('السعر: الأقل أولاً'),
                          ),
                          PopupMenuItem(
                            value: 'priceDesc',
                            child: Text('السعر: الأعلى أولاً'),
                          ),
                        ],
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.sort_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _pad(
                  _sectionHeader(
                    state.listTitle,
                    trailing: Text(
                      '${products.length} منتج',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                _pad(
                  const Text(
                    'الأسعار والتوفر من نسخة الكتالوج المرفقة وليست بيانات لحظية.',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (visible.isEmpty)
          SliverToBoxAdapter(child: _noResults())
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final cols = (constraints.crossAxisExtent / 150).floor().clamp(
                  1,
                  5,
                );
                return SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols.toInt(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 310,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (_, index) => ProductCard(
                    key: ValueKey(visible[index].id),
                    product: visible[index],
                  ),
                );
              },
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: visible.length < products.length
                ? OutlinedButton(
                    onPressed: state.loadMore,
                    child: Text(
                      'عرض المزيد (${visible.length} من ${products.length})',
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: child,
  );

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
              Text(
                _greeting,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 2),
              Text(
                state.userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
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
                const Icon(
                  Icons.notifications_none_rounded,
                  size: 24,
                  color: AppColors.ink2,
                ),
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

  Widget _location() => const Row(
    children: [
      Icon(Icons.location_on_outlined, size: 16, color: AppColors.muted),
      SizedBox(width: 6),
      Expanded(
        child: Text(
          'دليل المنصورة • بيانات الكتالوج المحلي',
          style: TextStyle(fontSize: 13, color: AppColors.muted),
        ),
      ),
    ],
  );

  Widget _banner(AppState state) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(26),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'كتالوج الأدوية والمنتجات',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${state.catalog.products.length} منتج • ${state.catalog.categories.length - 1} قسم',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => state.setTab(AppTab.cats),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                ),
                child: const Text('تصفح الأقسام'),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const Icon(Icons.medication_outlined, size: 70, color: Colors.white),
      ],
    ),
  );

  Widget _sectionHeader(String title, {required Widget trailing}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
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
        itemCount: state.catalog.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = state.catalog.categories[i];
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
          Text(
            'مفيش نتائج للبحث ده',
            style: TextStyle(fontSize: 15, color: AppColors.muted),
          ),
        ],
      ),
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
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
