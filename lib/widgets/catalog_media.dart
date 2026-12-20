import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_toast.dart';
import '../data/models.dart';

class CatalogImage extends StatelessWidget {
  const CatalogImage({
    super.key,
    required this.path,
    this.icon = Icons.medication_outlined,
  });
  final String path;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Icon(icon, size: 44, color: AppColors.chevron),
    );
    if (path.isEmpty) return fallback;
    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class AvailabilityLabel extends StatelessWidget {
  const AvailabilityLabel({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final color = product.available
        ? const Color(0xFF237B48)
        : AppColors.danger;
    return Text(
      product.status.isEmpty
          ? (product.available ? 'متاح لدى المصدر' : 'غير متاح لدى المصدر')
          : product.status,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
    );
  }
}

Future<void> openExternal(String link) async {
  final uri = Uri.tryParse(link);
  if (uri == null ||
      !['https', 'http'].contains(uri.scheme) ||
      uri.host.isEmpty) {
    AppToast.show('الرابط غير متاح');
    return;
  }
  try {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      AppToast.show('تعذر فتح الرابط');
    }
  } catch (_) {
    AppToast.show('تعذر فتح الرابط');
  }
}
