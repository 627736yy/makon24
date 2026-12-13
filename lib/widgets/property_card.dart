import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/property.dart';
import 'common.dart';

/// Lenta va qidiruv uchun e'lon kartasi. Rasm — aynan shu e'lonning asosiy rasmi
/// (backenddagi birinchi rasm); rasm bo'lmasa placeholder, begona rasm emas.
class PropertyCard extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;
  final bool showFavorite;
  final double imageHeight;

  const PropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    this.showFavorite = true,
    this.imageHeight = 180,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                NetworkImageBox(
                  url: property.imageUrl,
                  height: imageHeight,
                  width: double.infinity,
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Wrap(
                    spacing: 6,
                    children: [
                      _Badge(property.typeLabel, AppColors.primary),
                      if (!property.isActive) _Badge(property.statusLabel, AppColors.warning),
                    ],
                  ),
                ),
                if (property.images.length > 1)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: _Badge('${property.images.length} ta rasm', Colors.black54,
                        icon: Icons.photo_library_outlined),
                  ),
                if (showFavorite)
                  Positioned(top: 6, right: 6, child: FavoriteButton(propertyId: property.id)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.priceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    property.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 15, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          property.locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      _Info(Icons.category_outlined, property.categoryLabel),
                      if (property.rooms != null)
                        _Info(Icons.bed_outlined, Formatters.rooms(property.rooms)),
                      if (property.area != null)
                        _Info(Icons.square_foot, Formatters.area(property.area)),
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

/// Kichik gorizontal e'lon qatori (mening e'lonlarim, sevimlilar).
class PropertyListTile extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;
  final Widget? trailing;
  final Widget? footer;

  const PropertyListTile({
    super.key,
    required this.property,
    required this.onTap,
    this.trailing,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NetworkImageBox(
                    url: property.imageUrl,
                    width: 96,
                    height: 84,
                    iconSize: 28,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          property.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          property.locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          property.priceLabel,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            StatusChip.property(property.status, property.statusLabel),
                            StatusChip(label: property.typeLabel, color: AppColors.textMuted),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;

  const _Badge(this.text, this.color, {this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(9)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Info(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      ],
    );
  }
}
