import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/property_filter.dart';
import '../../services/api_service.dart';
import '../../services/app_state.dart';
import '../../services/property_pager.dart';
import '../../widgets/property_grid.dart';

/// Qidiruv: matn + filtrlar + saralash. Natijalar serverda filtrlanadi va sahifalanadi.
class SearchScreen extends StatefulWidget {
  final ValueNotifier<PropertyFilter?> requests;

  const SearchScreen({super.key, required this.requests});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final pager = PropertyPager();
  final queryController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    widget.requests.addListener(_onExternalRequest);
    PropertyEvents.instance.addListener(_onPropertiesChanged);
    final initial = widget.requests.value;
    if (initial != null) {
      queryController.text = initial.query;
      widget.requests.value = null;
    }
    pager.refresh(initial ?? PropertyFilter.empty);
  }

  @override
  void dispose() {
    widget.requests.removeListener(_onExternalRequest);
    PropertyEvents.instance.removeListener(_onPropertiesChanged);
    _debounce?.cancel();
    pager.dispose();
    queryController.dispose();
    super.dispose();
  }

  void _onPropertiesChanged() => pager.refresh();

  void _onExternalRequest() {
    final request = widget.requests.value;
    if (request == null) return;
    widget.requests.value = null;
    queryController.text = request.query;
    _apply(request);
  }

  void _apply(PropertyFilter filter) {
    _debounce?.cancel();
    pager.refresh(filter);
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      pager.refresh(pager.filter.withQuery(value));
    });
  }

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<PropertyFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FilterSheet(initial: pager.filter.withQuery(queryController.text)),
    );
    if (result != null) _apply(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth > 1200 ? 1200.0 : constraints.maxWidth;
            final side = (constraints.maxWidth - width) / 2 + 16;
            return ListenableBuilder(
              listenable: pager,
              builder: (context, _) {
                final active = pager.filter.activeFilters;
                return NotificationListener<ScrollNotification>(
                  onNotification: (n) => handleScrollForPager(n, pager),
                  child: RefreshIndicator(
                    onRefresh: pager.refresh,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(side, 20, side, 8),
                          sliver: SliverList.list(children: [
                            const Text(
                              'Uy-joy qidirish',
                              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: queryController,
                                    onChanged: _onQueryChanged,
                                    textInputAction: TextInputAction.search,
                                    onSubmitted: (v) => _apply(pager.filter.withQuery(v)),
                                    decoration: InputDecoration(
                                      hintText: 'Sarlavha, shahar yoki manzil...',
                                      prefixIcon: const Icon(Icons.search),
                                      suffixIcon: queryController.text.isEmpty
                                          ? null
                                          : IconButton(
                                              tooltip: 'Tozalash',
                                              icon: const Icon(Icons.close),
                                              onPressed: () {
                                                queryController.clear();
                                                _apply(pager.filter.withQuery(''));
                                              },
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Badge(
                                  isLabelVisible: active.isNotEmpty,
                                  label: Text('${active.length}'),
                                  child: IconButton.filled(
                                    tooltip: 'Filtrlar',
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      minimumSize: const Size(50, 50),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(AppRadius.field),
                                      ),
                                    ),
                                    onPressed: _openFilters,
                                    icon: const Icon(Icons.tune, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _QuickTypeChips(
                              selected: pager.filter.propertyType,
                              onChanged: (type) => _apply(PropertyFilter(
                                query: pager.filter.query,
                                city: pager.filter.city,
                                propertyType: type,
                                category: pager.filter.category,
                                minPrice: pager.filter.minPrice,
                                maxPrice: pager.filter.maxPrice,
                                minRooms: pager.filter.minRooms,
                                minArea: pager.filter.minArea,
                                maxArea: pager.filter.maxArea,
                                sort: pager.filter.sort,
                              )),
                            ),
                            if (active.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  for (final f in active)
                                    InputChip(
                                      label: Text(f.label),
                                      onDeleted: () => _apply(pager.filter.without(f.key)),
                                      deleteButtonTooltipMessage: 'Olib tashlash',
                                    ),
                                  TextButton.icon(
                                    onPressed: () => _apply(pager.filter.cleared()),
                                    icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                                    label: const Text('Filtrlarni tozalash'),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 10),
                            if (pager.loadedOnce && pager.error == null)
                              Text(
                                'Topilgan eʼlonlar: ${pager.totalElements}',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                              ),
                            const SizedBox(height: 12),
                          ]),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(side, 0, side, 24),
                          sliver: PagerResultSlivers(
                            pager: pager,
                            maxWidth: width - 32,
                            emptyTitle: 'Mos eʼlon topilmadi',
                            emptySubtitle: 'Qidiruv soʻzini yoki filtrlarni oʻzgartirib koʻring.',
                            emptyActionLabel: pager.filter.hasActiveFilters ? 'Filtrlarni tozalash' : null,
                            onEmptyAction: pager.filter.hasActiveFilters
                                ? () => _apply(pager.filter.cleared())
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _QuickTypeChips extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onChanged;

  const _QuickTypeChips({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, String? value) => ChoiceChip(
          label: Text(label),
          selected: selected == value,
          onSelected: (_) => onChanged(value),
        );
    return Wrap(
      spacing: 8,
      children: [chip('Barchasi', null), chip('Sotuv', 'SALE'), chip('Ijara', 'RENT')],
    );
  }
}

/// Filtrlar oynasi: yo'nalish, mulk turi, shahar, narx, xona, maydon, saralash.
class FilterSheet extends StatefulWidget {
  final PropertyFilter initial;

  const FilterSheet({super.key, required this.initial});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  final formKey = GlobalKey<FormState>();
  late String? propertyType = widget.initial.propertyType;
  late String? category = widget.initial.category;
  late String? city = widget.initial.city;
  late String sort = widget.initial.sort;
  late final minPrice = TextEditingController(text: _num(widget.initial.minPrice));
  late final maxPrice = TextEditingController(text: _num(widget.initial.maxPrice));
  late final minArea = TextEditingController(text: _num(widget.initial.minArea));
  late final maxArea = TextEditingController(text: _num(widget.initial.maxArea));
  late int? minRooms = widget.initial.minRooms;

  List<String> cities = [];
  bool citiesLoading = true;
  String? citiesError;

  static String _num(double? v) =>
      v == null ? '' : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  @override
  void dispose() {
    minPrice.dispose();
    maxPrice.dispose();
    minArea.dispose();
    maxArea.dispose();
    super.dispose();
  }

  Future<void> _loadCities() async {
    setState(() {
      citiesLoading = true;
      citiesError = null;
    });
    try {
      final result = await ApiService.getCities();
      if (!mounted) return;
      setState(() {
        cities = result;
        if (city != null && !cities.any((c) => c.toLowerCase() == city!.toLowerCase())) {
          cities = [city!, ...cities];
        }
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => citiesError = e.message);
    } finally {
      if (mounted) setState(() => citiesLoading = false);
    }
  }

  String? _validateNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = Formatters.parseNumber(value);
    if (parsed == null || parsed < 0) return 'Musbat son kiriting';
    return null;
  }

  void _apply() {
    if (!formKey.currentState!.validate()) return;
    final minP = Formatters.parseNumber(minPrice.text);
    final maxP = Formatters.parseNumber(maxPrice.text);
    final minA = Formatters.parseNumber(minArea.text);
    final maxA = Formatters.parseNumber(maxArea.text);
    if (minP != null && maxP != null && minP > maxP) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal narx maksimal narxdan katta boʻlmasin')),
      );
      return;
    }
    if (minA != null && maxA != null && minA > maxA) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal maydon maksimal maydondan katta boʻlmasin')),
      );
      return;
    }
    Navigator.pop(
      context,
      PropertyFilter(
        query: widget.initial.query,
        propertyType: propertyType,
        category: category,
        city: city,
        minPrice: minP,
        maxPrice: maxP,
        minRooms: minRooms,
        minArea: minA,
        maxArea: maxA,
        sort: sort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: formKey,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Filtrlar', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, PropertyFilter(query: widget.initial.query)),
                  child: const Text('Tozalash'),
                ),
              ],
            ),
            _title('Eʼlon turi'),
            _choices(Labels.propertyTypes, propertyType, (v) => setState(() => propertyType = v)),
            _title('Mulk turi'),
            _choices(Labels.categories, category, (v) => setState(() => category = v)),
            _title('Shahar / tuman'),
            if (citiesLoading)
              const LinearProgressIndicator()
            else if (citiesError != null)
              Row(children: [
                Expanded(child: Text(citiesError!, style: const TextStyle(color: AppColors.danger))),
                TextButton(onPressed: _loadCities, child: const Text('Qayta urinish')),
              ])
            else
              DropdownButtonFormField<String?>(
                initialValue: city,
                isExpanded: true,
                decoration: const InputDecoration(hintText: 'Barcha shaharlar'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('Barcha shaharlar')),
                  for (final c in cities) DropdownMenuItem<String?>(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => city = v),
              ),
            _title('Narx (soʻm)'),
            Row(children: [
              Expanded(child: _numberField(minPrice, 'dan')),
              const SizedBox(width: 12),
              Expanded(child: _numberField(maxPrice, 'gacha')),
            ]),
            _title('Xonalar soni (kamida)'),
            Wrap(
              spacing: 8,
              children: [
                for (final rooms in [null, 1, 2, 3, 4, 5])
                  ChoiceChip(
                    label: Text(rooms == null ? 'Farqi yoʻq' : '$rooms+'),
                    selected: minRooms == rooms,
                    onSelected: (_) => setState(() => minRooms = rooms),
                  ),
              ],
            ),
            _title('Maydon (m²)'),
            Row(children: [
              Expanded(child: _numberField(minArea, 'dan')),
              const SizedBox(width: 12),
              Expanded(child: _numberField(maxArea, 'gacha')),
            ]),
            _title('Saralash'),
            _choices(Labels.sorts, sort, (v) => setState(() => sort = v ?? 'newest'), allowNone: false),
            const SizedBox(height: 22),
            FilledButton(onPressed: _apply, child: const Text('Natijalarni koʻrsatish')),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  Widget _numberField(TextEditingController controller, String hint) => TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(hintText: hint),
        validator: _validateNumber,
      );

  Widget _choices(Map<String, String> options, String? selected, ValueChanged<String?> onChanged,
      {bool allowNone = true}) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        if (allowNone)
          ChoiceChip(
            label: const Text('Barchasi'),
            selected: selected == null,
            onSelected: (_) => onChanged(null),
          ),
        for (final entry in options.entries)
          ChoiceChip(
            label: Text(entry.value),
            selected: selected == entry.key,
            onSelected: (_) => onChanged(entry.key),
          ),
      ],
    );
  }
}
