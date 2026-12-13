import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../services/app_state.dart';
import '../../widgets/common.dart';
import '../map/osm_tiles.dart';
import 'add_property_screen.dart';

Future<void> openPropertyDetails(BuildContext context, Property property) {
  return Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => PropertyDetailsScreen(propertyId: property.id, initial: property)),
  );
}

/// E'lon tafsilotlari. Har ochilganda backenddan yangi ma'lumot olinadi.
class PropertyDetailsScreen extends StatefulWidget {
  final int propertyId;
  final Property? initial;

  const PropertyDetailsScreen({super.key, required this.propertyId, this.initial});

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  Property? property;
  bool loading = true;
  String? error;
  int imageIndex = 0;
  bool busy = false;

  bool get isOwner =>
      property != null && property!.ownerId == SessionController.instance.user?.id;

  @override
  void initState() {
    super.initState();
    property = widget.initial;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final fresh = await ApiService.getProperty(widget.propertyId);
      if (!mounted) return;
      setState(() {
        property = fresh;
        if (imageIndex >= fresh.galleryUrls.length) imageIndex = 0;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _edit() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddPropertyScreen(existing: property)),
    );
    if (changed == true) {
      PropertyEvents.instance.changed();
      _load();
    }
  }

  Future<void> _changeStatus(String status) async {
    setState(() => busy = true);
    try {
      final updated = await ApiService.updatePropertyStatus(property!.id, status);
      if (!mounted) return;
      setState(() => property = updated);
      PropertyEvents.instance.changed();
      showMessage(context, 'Holat yangilandi: ${updated.statusLabel}');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: 'Eʼlonni oʻchirish',
      message: '"${property!.title}" eʼlonini va uning rasmlarini oʻchirmoqchimisiz? '
          'Bu amalni qaytarib boʻlmaydi.',
      confirmLabel: 'Oʻchirish',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => busy = true);
    try {
      await ApiService.deleteProperty(property!.id);
      PropertyEvents.instance.changed();
      if (!mounted) return;
      showMessage(context, 'Eʼlon oʻchirildi');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => busy = false);
        showMessage(context, e.message);
      }
    }
  }

  Future<void> _sendInquiry() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => InquirySheet(property: property!),
    );
    if (sent == true && mounted) {
      showMessage(context, 'Murojaatingiz yuborildi. Javobni “Murojaatlar” boʻlimida kuzating.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = property;
    if (p == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Eʼlon')),
        body: loading
            ? const LoadingView()
            : ErrorView(message: error ?? 'Eʼlon topilmadi.', onRetry: _load),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              actions: [
                FavoriteButton(propertyId: p.id),
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(background: _gallery(p)),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: _content(p),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: isOwner ? _ownerActions(p) : _clientActions(p),
      ),
    );
  }

  Widget _gallery(Property p) {
    final urls = p.galleryUrls;
    if (urls.isEmpty) {
      return const NetworkImageBox(url: null, iconSize: 70);
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: urls.length,
          onPageChanged: (i) => setState(() => imageIndex = i),
          itemBuilder: (context, index) => GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _FullScreenGallery(urls: urls, initialIndex: index),
              ),
            ),
            child: NetworkImageBox(url: urls[index], iconSize: 70),
          ),
        ),
        if (urls.length > 1)
          Positioned(
            bottom: 14,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < urls.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == imageIndex ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == imageIndex ? Colors.white : Colors.white60,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
        if (urls.length > 1)
          Positioned(
            top: 90,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
              child: Text('${imageIndex + 1} / ${urls.length}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }

  Widget _content(Property p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (loading) const LinearProgressIndicator(minHeight: 2),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('Yangilab boʻlmadi: $error', style: const TextStyle(color: AppColors.danger)),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            StatusChip(label: p.typeLabel, color: AppColors.primary),
            StatusChip(label: p.categoryLabel, color: AppColors.textMuted),
            if (!p.isActive || isOwner) StatusChip.property(p.status, p.statusLabel),
          ],
        ),
        const SizedBox(height: 14),
        Text(p.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text(
          p.priceLabel,
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.primary),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.location_on_outlined, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(child: SelectableText(p.locationLabel)),
          ],
        ),
        const SizedBox(height: 22),
        const Text('Uy haqida maʼlumot', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _fact(Icons.category_outlined, 'Mulk turi', p.categoryLabel),
            _fact(Icons.sell_outlined, 'Eʼlon turi', p.typeLabel),
            _fact(Icons.bed_outlined, 'Xonalar', Formatters.rooms(p.rooms)),
            _fact(Icons.square_foot, 'Maydon', Formatters.area(p.area)),
            _fact(Icons.location_city_outlined, 'Shahar', p.city),
          ],
        ),
        const SizedBox(height: 22),
        const Text('Tavsif', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SelectableText(
          p.description.isEmpty ? 'Tavsif kiritilmagan.' : p.description,
          style: const TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF4F5A55)),
        ),
        const SizedBox(height: 22),
        const Text('Joylashuv', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (p.hasLocation)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: SizedBox(
              height: 220,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(p.latitude!, p.longitude!),
                  initialZoom: 15,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag | InteractiveFlag.doubleTapZoom,
                  ),
                ),
                children: [
                  osmTileLayer(),
                  MarkerLayer(markers: [
                    Marker(
                      point: LatLng(p.latitude!, p.longitude!),
                      width: 44,
                      height: 44,
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.location_pin, color: AppColors.danger, size: 44),
                    ),
                  ]),
                  const OsmAttribution(),
                ],
              ),
            ),
          )
        else
          const Text('Eʼlon egasi xaritadagi joylashuvni koʻrsatmagan.',
              style: TextStyle(color: AppColors.textMuted)),
        const SizedBox(height: 22),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primarySoft,
              child: Text(
                (p.ownerName ?? '?').trim().isEmpty ? '?' : p.ownerName!.trim()[0].toUpperCase(),
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(isOwner ? 'Bu sizning eʼloningiz' : (p.ownerName ?? 'Eʼlon egasi')),
            subtitle: Text('Joylangan: ${Formatters.date(p.createdAt)}'),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _fact(IconData icon, String label, String value) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                Text(value.isEmpty ? '—' : value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _clientActions(Property p) {
    return SizedBox(
      height: 52,
      child: FilledButton.icon(
        onPressed: p.isActive ? _sendInquiry : null,
        icon: const Icon(Icons.chat_bubble_outline),
        label: Text(p.isActive ? 'Murojaat yuborish' : 'Eʼlon faol emas'),
      ),
    );
  }

  Widget _ownerActions(Property p) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: busy ? null : _edit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Tahrirlash'),
            ),
          ),
        ),
        const SizedBox(width: 10),
        PopupMenuButton<String>(
          enabled: !busy,
          tooltip: 'Boshqa amallar',
          onSelected: (value) => value == 'delete' ? _delete() : _changeStatus(value),
          itemBuilder: (_) => [
            for (final entry in Labels.propertyStatuses.entries)
              if (entry.key != p.status)
                PopupMenuItem(value: entry.key, child: Text('Holat: ${entry.value}')),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Oʻchirish', style: TextStyle(color: AppColors.danger)),
            ),
          ],
          child: Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primary),
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: busy
                ? const Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.more_vert, color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

/// Murojaat yuborish oynasi.
class InquirySheet extends StatefulWidget {
  final Property property;

  const InquirySheet({super.key, required this.property});

  @override
  State<InquirySheet> createState() => _InquirySheetState();
}

class _InquirySheetState extends State<InquirySheet> {
  final formKey = GlobalKey<FormState>();
  late final message = TextEditingController(
    text: 'Assalomu alaykum! “${widget.property.title}” eʼloni boʻyicha murojaat qilyapman. ',
  );
  late final phone = TextEditingController(
    text: Formatters.phone(SessionController.instance.user?.phone),
  );
  bool sending = false;

  @override
  void dispose() {
    message.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => sending = true);
    try {
      await ApiService.sendInquiry(
        propertyId: widget.property.id,
        message: message.text.trim(),
        contactPhone: phone.text.replaceAll(RegExp(r'\D'), ''),
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => sending = false);
        showMessage(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: formKey,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text('Eʼlon egasiga murojaat',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(widget.property.title, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 18),
            TextFormField(
              controller: message,
              maxLines: 5,
              maxLength: 1000,
              decoration: const InputDecoration(labelText: 'Xabaringiz', alignLabelWithHint: true),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.length < 5) return 'Xabar kamida 5 ta belgidan iborat boʻlsin';
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Bogʻlanish uchun telefon',
                prefixIcon: Icon(Icons.phone_outlined),
                helperText: 'Raqamingizni faqat eʼlon egasi koʻradi',
              ),
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.isEmpty) return null;
                if (digits.length != 9 && (digits.length < 12 || digits.length > 15)) {
                  return 'Telefon raqamni toʻgʻri kiriting';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: sending ? null : _send,
                icon: sending
                    ? const SizedBox(
                        width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send),
                label: const Text('Yuborish'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FullScreenGallery extends StatefulWidget {
  final List<String> urls;
  final int initialIndex;

  const _FullScreenGallery({required this.urls, required this.initialIndex});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late final controller = PageController(initialPage: widget.initialIndex);
  late int index = widget.initialIndex;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${index + 1} / ${widget.urls.length}', style: const TextStyle(color: Colors.white)),
      ),
      body: PageView.builder(
        controller: controller,
        itemCount: widget.urls.length,
        onPageChanged: (i) => setState(() => index = i),
        itemBuilder: (context, i) => InteractiveViewer(
          maxScale: 4,
          child: Center(child: NetworkImageBox(url: widget.urls[i], fit: BoxFit.contain, iconSize: 70)),
        ),
      ),
    );
  }
}
