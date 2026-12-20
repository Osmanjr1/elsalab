import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_toast.dart';
import '../data/models.dart';
import '../data/static_data.dart';
import '../state/app_state.dart';
import '../widgets/catalog_media.dart';

class DirectoryScreen extends StatelessWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = AppScope.of(context).catalog;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('دليل المنصورة'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'الصيدليات'),
              Tab(text: 'المستشفيات'),
              Tab(text: 'أدوية مرجعية'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _Pharmacies(items: catalog.pharmacies),
            _Hospitals(
              items: catalog.hospitals,
              emergency: catalog.emergencyNumbers,
            ),
            _Verified(items: catalog.verifiedMedicines),
          ],
        ),
      ),
    );
  }
}

class _Pharmacies extends StatefulWidget {
  const _Pharmacies({required this.items});
  final List<Pharmacy> items;
  @override
  State<_Pharmacies> createState() => _PharmaciesState();
}

class _PharmaciesState extends State<_Pharmacies> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final words = normalizeSearch(_query).split(' ').where((x) => x.isNotEmpty);
    final items = widget.items
        .where((p) => words.every(p.searchText.contains))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'اسم الصيدلية أو العنوان أو الهاتف',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${items.length} صيدلية • بيانات من الملف المرفق',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('لا توجد نتائج'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _PharmacyCard(item: items[i]),
                ),
        ),
      ],
    );
  }
}

class _PharmacyCard extends StatelessWidget {
  const _PharmacyCard({required this.item});
  final Pharmacy item;
  @override
  Widget build(BuildContext context) => _DirectoryCard(
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 66,
            height: 66,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: CatalogImage(
              path: item.logo,
              icon: Icons.local_pharmacy_outlined,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.address.isEmpty ? 'العنوان غير مذكور' : item.address,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                if (item.rating != null && item.ratingCount > 0)
                  Text(
                    '★ ${item.rating!.toStringAsFixed(1)}  (${item.ratingCount} تقييم)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9C650B),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      if (item.phones.isNotEmpty)
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [for (final phone in item.phones) _CopyChip(value: phone)],
        )
      else
        const Text(
          'لا يوجد هاتف موثق في الملف',
          style: TextStyle(fontSize: 12),
        ),
      if (item.note.isNotEmpty)
        Text(
          item.note,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      Text(
        'المصدر: ${item.sourceName}  •  ${item.checked}',
        style: const TextStyle(fontSize: 11, color: AppColors.muted),
      ),
      Wrap(
        spacing: 6,
        children: [
          if (item.mapUrl.isNotEmpty)
            TextButton.icon(
              onPressed: () => openExternal(item.mapUrl),
              icon: const Icon(Icons.map_outlined, size: 18),
              label: const Text('الخريطة'),
            ),
          if (item.source.isNotEmpty)
            TextButton.icon(
              onPressed: () => openExternal(item.source),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('المصدر'),
            ),
        ],
      ),
    ],
  );
}

class _Hospitals extends StatelessWidget {
  const _Hospitals({required this.items, required this.emergency});
  final List<Map<String, dynamic>> items, emergency;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text(
        'بيانات مرجعية من الملف؛ تحقق من المستشفى مباشرة قبل الاعتماد على مواعيد الاستقبال.',
        style: TextStyle(color: AppColors.muted, fontSize: 12),
      ),
      const SizedBox(height: 10),
      for (final h in items) ...[
        _DirectoryCard(
          children: [
            Text(
              dataText(h['name_ar']),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            Text(
              dataText(h['area_ar']),
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            if (dataText(h['phone']).isNotEmpty)
              _CopyChip(value: dataText(h['phone'])),
            if (dataText(h['emergency_hours_ar']).isNotEmpty)
              Text('الاستقبال في الملف: ${dataText(h['emergency_hours_ar'])}'),
            if (dataText(h['other_hours_ar']).isNotEmpty)
              Text(
                dataText(h['other_hours_ar']),
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            Wrap(
              children: [
                if (dataText(h['maps_url']).isNotEmpty)
                  TextButton.icon(
                    onPressed: () => openExternal(dataText(h['maps_url'])),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('الخريطة'),
                  ),
                if (dataText(h['source_url']).isNotEmpty)
                  TextButton(
                    onPressed: () => openExternal(dataText(h['source_url'])),
                    child: const Text('المصدر'),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
      const Text(
        'أرقام الطوارئ الواردة في الملف',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      for (final e in emergency)
        _DirectoryCard(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dataText(e['title_ar']),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                _CopyChip(value: dataText(e['number'])),
              ],
            ),
            if (dataText(e['source_url']).isNotEmpty)
              TextButton(
                onPressed: () => openExternal(dataText(e['source_url'])),
                child: const Text('المصدر'),
              ),
          ],
        ),
    ],
  );
}

class _Verified extends StatelessWidget {
  const _Verified({required this.items});
  final List<Map<String, dynamic>> items;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text(
        'منتجات مرجعية منفصلة من الملف. الأسعار ليست محدثة لحظيًا؛ ولا توجد عملية بيع أو وصفة طبية داخل التطبيق.',
        style: TextStyle(color: AppColors.muted, fontSize: 12),
      ),
      const SizedBox(height: 12),
      for (final v in items) ...[
        _DirectoryCard(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 88,
                  height: 88,
                  child: CatalogImage(path: assetPath(v['image_file'])),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dataText(v['name_ar']),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        dataText(v['name_en']),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      Text(dataText(v['pack_ar'])),
                      Text(
                        dataText(v['kind_ar']),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      if (v['price'] is num)
                        Text(
                          StaticData.money(v['price'] as num),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'المصدر: ${dataText(v['pharmacy'])}',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            if (dataText(v['source_url']).isNotEmpty)
              TextButton(
                onPressed: () => openExternal(dataText(v['source_url'])),
                child: const Text('صفحة المصدر'),
              ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    ],
  );
}

class _CopyChip extends StatelessWidget {
  const _CopyChip({required this.value});
  final String value;
  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: const Icon(Icons.copy_rounded, size: 15),
    label: Text(value, textDirection: TextDirection.ltr),
    onPressed: () async {
      await Clipboard.setData(ClipboardData(text: value));
      AppToast.show('تم نسخ الرقم');
    },
  );
}

class _DirectoryCard extends StatelessWidget {
  const _DirectoryCard({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
}
