import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/property_filter.dart';
import '../../services/app_state.dart';
import '../../services/property_pager.dart';
import '../../widgets/property_grid.dart';
import '../inquiries/inquiries_screen.dart';
import '../properties/add_property_screen.dart';

class _CategoryOption {
  final String label;
  final PropertyFilter filter;

  const _CategoryOption(this.label, this.filter);
}

const _categoryOptions = [
  _CategoryOption('Barchasi', PropertyFilter()),
  _CategoryOption('Sotuv', PropertyFilter(propertyType: 'SALE')),
  _CategoryOption('Ijara', PropertyFilter(propertyType: 'RENT')),
  _CategoryOption('Kvartira', PropertyFilter(category: 'APARTMENT')),
  _CategoryOption('Hovli / uy', PropertyFilter(category: 'HOUSE')),
  _CategoryOption('Ofis', PropertyFilter(category: 'OFFICE')),
  _CategoryOption('Yer', PropertyFilter(category: 'LAND')),
  _CategoryOption('Tijorat', PropertyFilter(category: 'COMMERCIAL')),
];

/// Bosh sahifa: backenddagi faol e'lonlar (eng yangilari), kategoriya bo'yicha server filtri.
class HomeFeedScreen extends StatefulWidget {
  final void Function(PropertyFilter filter) onOpenSearch;
  final void Function(int tab) onOpenTab;

  const HomeFeedScreen({super.key, required this.onOpenSearch, required this.onOpenTab});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final pager = PropertyPager(pageSize: 12);
  final searchController = TextEditingController();
  int selectedCategory = 0;

  @override
  void initState() {
    super.initState();
    pager.refresh();
    PropertyEvents.instance.addListener(_onPropertiesChanged);
  }

  @override
  void dispose() {
    PropertyEvents.instance.removeListener(_onPropertiesChanged);
    pager.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _onPropertiesChanged() => pager.refresh();

  void _selectCategory(int index) {
    setState(() => selectedCategory = index);
    pager.refresh(_categoryOptions[index].filter);
  }

  void _submitSearch(String text) {
    widget.onOpenSearch(_categoryOptions[selectedCategory].filter.withQuery(text.trim()));
  }

  Future<void> _addProperty() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
    );
    if (created == true) PropertyEvents.instance.changed();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-property',
        onPressed: _addProperty,
        icon: const Icon(Icons.add),
        label: const Text('Eʼlon joylash'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 800;
            final padding = isWide ? 48.0 : 20.0;
            final contentWidth = (constraints.maxWidth > 1200 ? 1200.0 : constraints.maxWidth) - padding * 2;
            final sidePadding = (constraints.maxWidth - contentWidth) / 2;

            return ListenableBuilder(
              listenable: pager,
              builder: (context, _) => NotificationListener<ScrollNotification>(
                onNotification: (n) => handleScrollForPager(n, pager),
                child: RefreshIndicator(
                  onRefresh: pager.refresh,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(sidePadding, 20, sidePadding, 0),
                        sliver: SliverList.list(children: [
                          _buildHeader(),
                          const SizedBox(height: 24),
                          _buildWelcome(),
                          const SizedBox(height: 20),
                          _buildSearch(),
                          const SizedBox(height: 24),
                          _buildCategories(),
                          const SizedBox(height: 24),
                          _buildFeaturedBanner(),
                          const SizedBox(height: 26),
                          _buildSectionTitle(),
                          const SizedBox(height: 14),
                        ]),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(sidePadding, 0, sidePadding, 90),
                        sliver: PagerResultSlivers(
                          pager: pager,
                          maxWidth: contentWidth,
                          emptyTitle: 'Hozircha eʼlonlar yoʻq',
                          emptySubtitle: 'Birinchi boʻlib eʼlon joylashtiring.',
                          emptyActionLabel: 'Eʼlon joylash',
                          onEmptyAction: _addProperty,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.home_work_outlined, color: Colors.white, size: 25),
        ),
        const SizedBox(width: 10),
        const Text(
          'Makon24',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.primary),
        ),
        const Spacer(),
        ListenableBuilder(
          listenable: InquiryBadgeController.instance,
          builder: (context, _) {
            final count = InquiryBadgeController.instance.newCount;
            return IconButton(
              tooltip: 'Murojaatlar',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InquiriesScreen()),
              ),
              icon: Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.notifications_none_rounded, size: 27),
              ),
            );
          },
        ),
        const SizedBox(width: 4),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => widget.onOpenTab(4),
          child: const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primarySoft,
            child: Icon(Icons.person_outline, color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcome() {
    final name = SessionController.instance.user?.fullName.split(' ').first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (name != null && name.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('Salom, $name!', style: const TextStyle(color: AppColors.textMuted)),
          ),
        const Text(
          'Orzuingizdagi uyni',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        const Text(
          'biz bilan toping!',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        const Text(
          'Siz uchun eng yaxshi koʻchmas mulk takliflari',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildSearch() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Icon(Icons.search, color: AppColors.primary, size: 25),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _submitSearch,
              decoration: const InputDecoration(
                hintText: 'Uy, shahar yoki manzilni qidiring...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                hintStyle: TextStyle(fontSize: 14, color: AppColors.textSubtle),
              ),
            ),
          ),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _submitSearch(searchController.text),
              child: const SizedBox(
                width: 46,
                height: 46,
                child: Icon(Icons.tune, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Kategoriyalar', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 43,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categoryOptions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final selected = selectedCategory == index;
              return ChoiceChip(
                label: Text(_categoryOptions[index].label),
                selected: selected,
                showCheckmark: false,
                onSelected: (_) => _selectCategory(index),
                selectedColor: AppColors.primary,
                backgroundColor: Colors.white,
                side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF65716B),
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Yangi uyingiz\nsizni kutmoqda!',
                  style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Narx, xona va shahar boʻyicha\nfiltrlab qidiring.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 15),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 42),
                  ),
                  onPressed: () => widget.onOpenSearch(PropertyFilter.empty),
                  child: const Text('Kashf etish'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.apartment_rounded, color: Color(0xFFB9D9C9), size: 85),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Yangi eʼlonlar',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
        ),
        TextButton(
          onPressed: () => widget.onOpenSearch(_categoryOptions[selectedCategory].filter),
          child: const Text('Barchasini koʻrish'),
        ),
      ],
    );
  }
}
