import 'package:flutter/material.dart';

import '../features/properties/property_details_screen.dart';
import '../models/property.dart';
import '../services/property_pager.dart';
import 'common.dart';
import 'property_card.dart';

/// E'lonlar to'plami (sliver): kenglikka qarab 1–3 ustun, oxirida "yana yuklash".
class PropertySliverList extends StatelessWidget {
  final List<Property> items;
  final double maxWidth;

  const PropertySliverList({super.key, required this.items, required this.maxWidth});

  static int columnsFor(double width) => width >= 1000 ? 3 : (width >= 600 ? 2 : 1);

  @override
  Widget build(BuildContext context) {
    final columns = columnsFor(maxWidth);
    void open(Property p) => openPropertyDetails(context, p);

    if (columns == 1) {
      return SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) =>
            PropertyCard(property: items[index], onTap: () => open(items[index])),
      );
    }
    return SliverGrid.builder(
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 345,
      ),
      itemBuilder: (context, index) =>
          PropertyCard(property: items[index], onTap: () => open(items[index])),
    );
  }
}

/// Pager holatiga qarab: loading / error / empty / ro'yxat + "yana yuklash".
class PagerResultSlivers extends StatelessWidget {
  final PropertyPager pager;
  final double maxWidth;
  final String emptyTitle;
  final String? emptySubtitle;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  const PagerResultSlivers({
    super.key,
    required this.pager,
    required this.maxWidth,
    this.emptyTitle = 'Eʼlonlar topilmadi',
    this.emptySubtitle,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  @override
  Widget build(BuildContext context) {
    if (pager.loading && pager.items.isEmpty) {
      return const SliverToBoxAdapter(child: LoadingView(message: 'Eʼlonlar yuklanmoqda...'));
    }
    if (pager.error != null && pager.items.isEmpty) {
      return SliverToBoxAdapter(
        child: ErrorView(message: pager.error!, onRetry: () => pager.refresh()),
      );
    }
    if (pager.items.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyView(
          icon: Icons.search_off_rounded,
          title: emptyTitle,
          subtitle: emptySubtitle,
          actionLabel: emptyActionLabel,
          onAction: onEmptyAction,
        ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        PropertySliverList(items: pager.items, maxWidth: maxWidth),
        SliverToBoxAdapter(child: _LoadMore(pager: pager)),
      ],
    );
  }
}

class _LoadMore extends StatelessWidget {
  final PropertyPager pager;

  const _LoadMore({required this.pager});

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (pager.loadingMore) {
      child = const CircularProgressIndicator();
    } else if (pager.loadMoreError != null) {
      child = Column(
        children: [
          Text(pager.loadMoreError!, textAlign: TextAlign.center),
          TextButton(onPressed: pager.loadMore, child: const Text('Qayta urinish')),
        ],
      );
    } else if (pager.hasMore) {
      child = OutlinedButton.icon(
        onPressed: pager.loadMore,
        icon: const Icon(Icons.expand_more),
        label: const Text('Yana yuklash'),
      );
    } else {
      child = Text(
        'Jami: ${pager.totalElements} ta eʼlon',
        style: const TextStyle(color: Colors.grey),
      );
    }
    return Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Center(child: child));
  }
}

/// Ro'yxat oxiriga yaqinlashganda avtomatik keyingi sahifani yuklash.
bool handleScrollForPager(ScrollNotification notification, PropertyPager pager) {
  if (notification.metrics.axis == Axis.vertical &&
      notification.metrics.extentAfter < 600 &&
      pager.hasMore &&
      !pager.loadingMore &&
      pager.loadMoreError == null) {
    pager.loadMore();
  }
  return false;
}
