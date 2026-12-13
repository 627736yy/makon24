import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../widgets/common.dart';
import '../map/location_picker_screen.dart';

/// E'lon yaratish va tahrirlash formasi.
/// Natija: `true` — e'lon saqlandi (ro'yxatlar yangilanishi kerak).
class AddPropertyScreen extends StatefulWidget {
  /// Berilsa — tahrirlash rejimi.
  final Property? existing;

  const AddPropertyScreen({super.key, this.existing});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  static const maxImages = 10;
  static const maxImageBytes = 10 * 1024 * 1024;

  final formKey = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.existing?.title ?? '');
  late final description = TextEditingController(text: widget.existing?.description ?? '');
  late final price = TextEditingController(
      text: widget.existing?.price == null ? '' : Formatters.groupDigits(widget.existing!.price!));
  late final address = TextEditingController(text: widget.existing?.address ?? '');
  late final city = TextEditingController(text: widget.existing?.city ?? '');
  late final rooms = TextEditingController(text: widget.existing?.rooms?.toString() ?? '');
  late final area = TextEditingController(
      text: widget.existing?.area == null ? '' : Formatters.area(widget.existing!.area).replaceAll(' m²', ''));

  final ImagePicker picker = ImagePicker();
  final List<XFile> newImages = [];
  late List<PropertyImage> existingImages = List.of(widget.existing?.images ?? const []);

  late String propertyType = _valid(widget.existing?.propertyType, Labels.propertyTypes, 'SALE');
  late String category = _valid(widget.existing?.category, Labels.categories, 'APARTMENT');
  late LatLng? location = widget.existing?.hasLocation == true
      ? LatLng(widget.existing!.latitude!, widget.existing!.longitude!)
      : null;

  /// Saqlangan e'lon (rasm yuklash muvaffaqiyatsiz bo'lsa qayta yaratmaslik uchun).
  Property? saved;
  bool saving = false;
  bool pickingImages = false;
  double? uploadProgress;
  final Set<int> deletingImageIds = {};

  bool get isEdit => widget.existing != null || saved != null;
  int get totalImages => existingImages.length + newImages.length;

  static String _valid(String? value, Map<String, String> options, String fallback) =>
      value != null && options.containsKey(value) ? value : fallback;

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    price.dispose();
    address.dispose();
    city.dispose();
    rooms.dispose();
    area.dispose();
    super.dispose();
  }

  // ---------------- Rasmlar ----------------

  Future<void> pickImages() async {
    if (pickingImages || saving) return;
    final remaining = maxImages - totalImages;
    if (remaining <= 0) {
      showMessage(context, 'Koʻpi bilan $maxImages ta rasm qoʻshish mumkin');
      return;
    }
    setState(() => pickingImages = true);
    try {
      final images = await picker.pickMultiImage(imageQuality: 85, maxWidth: 2560, limit: remaining);
      if (!mounted || images.isEmpty) return;
      final accepted = <XFile>[];
      var tooLarge = 0;
      for (final image in images.take(remaining)) {
        if (await image.length() > maxImageBytes) {
          tooLarge++;
        } else {
          accepted.add(image);
        }
      }
      setState(() => newImages.addAll(accepted));
      if (tooLarge > 0 && mounted) {
        showMessage(context, '$tooLarge ta rasm 10 MB dan katta, qoʻshilmadi');
      } else if (images.length > remaining && mounted) {
        showMessage(context, 'Faqat $remaining ta rasm qoʻshildi (jami $maxImages tagacha)');
      }
    } catch (e) {
      if (mounted) showMessage(context, 'Rasm tanlashda xatolik yuz berdi');
    } finally {
      if (mounted) setState(() => pickingImages = false);
    }
  }

  Future<void> deleteExistingImage(PropertyImage image) async {
    final propertyId = saved?.id ?? widget.existing!.id;
    final ok = await confirmDialog(
      context,
      title: 'Rasmni oʻchirish',
      message: 'Bu rasm eʼlondan butunlay oʻchiriladi.',
      confirmLabel: 'Oʻchirish',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => deletingImageIds.add(image.id));
    try {
      await ApiService.deletePropertyImage(propertyId, image.id);
      if (!mounted) return;
      setState(() => existingImages.removeWhere((e) => e.id == image.id));
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => deletingImageIds.remove(image.id));
    }
  }

  // ---------------- Saqlash ----------------

  Map<String, dynamic> _payload() => {
        'title': title.text.trim(),
        'description': description.text.trim(),
        'price': Formatters.parseNumber(price.text),
        'propertyType': propertyType,
        'category': category,
        'address': address.text.trim(),
        'city': city.text.trim(),
        'rooms': rooms.text.trim().isEmpty ? null : int.tryParse(rooms.text.trim()),
        'area': Formatters.parseNumber(area.text),
        'latitude': location?.latitude,
        'longitude': location?.longitude,
      };

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) {
      showMessage(context, 'Belgilangan maydonlarni toʻgʻrilang');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => saving = true);
    try {
      final id = saved?.id ?? widget.existing?.id;
      final property = id == null
          ? await ApiService.createProperty(_payload())
          : await ApiService.updateProperty(id, _payload());
      saved = property;
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => saving = false);
        showMessage(context, e.message);
      }
      return;
    }

    if (newImages.isNotEmpty) {
      final uploaded = await _uploadImages();
      if (!uploaded) return;
    }

    if (!mounted) return;
    showMessage(context, widget.existing == null ? 'Eʼlon joylandi' : 'Eʼlon yangilandi');
    Navigator.pop(context, true);
  }

  /// Rasmlarni yuklaydi. Xato bo'lsa, e'lon saqlanganini aytib, qayta urinishni taklif qiladi.
  Future<bool> _uploadImages() async {
    setState(() => uploadProgress = 0);
    try {
      final uploaded = await ApiService.uploadPropertyImages(
        saved!.id,
        newImages,
        onProgress: (p) {
          if (mounted) setState(() => uploadProgress = p);
        },
      );
      if (!mounted) return false;
      setState(() {
        existingImages = [...existingImages, ...uploaded];
        newImages.clear();
        uploadProgress = null;
      });
      return true;
    } on ApiException catch (e) {
      if (!mounted) return false;
      setState(() {
        uploadProgress = null;
        saving = false;
      });
      final retry = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Rasmlar yuklanmadi'),
          content: Text(
            'Eʼlon maʼlumotlari saqlandi, lekin rasmlar yuklanmadi:\n\n${e.message}\n\n'
            'Qayta urinib koʻrasizmi? Eʼlon qayta yaratilmaydi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Rasmlarni tahrirlash'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Qayta urinish'),
            ),
          ],
        ),
      );
      if (retry == true && mounted) {
        setState(() => saving = true);
        return _uploadImages();
      }
      return false;
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // Agar e'lon saqlangan bo'lsa (rasm xatosidan keyin), chaqiruvchi ro'yxatni yangilasin.
        if (!didPop && !saving) Navigator.pop(context, saved != null);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.existing == null ? 'Yangi eʼlon' : 'Eʼlonni tahrirlash'),
          leading: BackButton(onPressed: saving ? null : () => Navigator.pop(context, saved != null)),
        ),
        body: Form(
          key: formKey,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text('Eʼlon maʼlumotlari',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('* belgili maydonlar majburiy',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  const SizedBox(height: 18),
                  _field(title, 'Eʼlon sarlavhasi *', maxLength: 150),
                  _field(description, 'Tavsif *', maxLines: 5, maxLength: 3000),
                  _field(
                    price,
                    propertyType == 'RENT' ? 'Oylik narx (soʻm) *' : 'Narxi (soʻm) *',
                    keyboard: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      final value = Formatters.parseNumber(v);
                      if (value == null) return 'Narxni raqamda kiriting';
                      if (value <= 0) return 'Narx musbat boʻlishi kerak';
                      if (value >= 1e13) return 'Narx juda katta';
                      return null;
                    },
                  ),
                  _label('Eʼlon turi *'),
                  SegmentedButton<String>(
                    segments: [
                      for (final e in Labels.propertyTypes.entries)
                        ButtonSegment(value: e.key, label: Text(e.value)),
                    ],
                    selected: {propertyType},
                    onSelectionChanged: saving ? null : (v) => setState(() => propertyType = v.first),
                  ),
                  const SizedBox(height: 14),
                  _label('Mulk turi *'),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    isExpanded: true,
                    items: [
                      for (final e in Labels.categories.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: saving ? null : (v) => setState(() => category = v ?? category),
                  ),
                  const SizedBox(height: 14),
                  _field(city, 'Shahar yoki tuman *', maxLength: 100),
                  _field(address, 'Toʻliq manzil *', maxLength: 200),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _field(
                          rooms,
                          'Xonalar soni',
                          keyboard: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final n = int.tryParse(v.trim());
                            if (n == null || n < 0 || n > 100) return '0–100 oraligʻida';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _field(
                          area,
                          'Maydon (m²)',
                          keyboard: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final n = Formatters.parseNumber(v);
                            if (n == null || n <= 0) return 'Musbat son kiriting';
                            if (n > 1000000) return 'Juda katta';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  _locationSection(),
                  const SizedBox(height: 20),
                  _imageSection(),
                  const SizedBox(height: 24),
                  if (uploadProgress != null) ...[
                    Text('Rasmlar yuklanmoqda: ${(uploadProgress! * 100).round()}%'),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: uploadProgress),
                    const SizedBox(height: 14),
                  ],
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: saving ? null : submit,
                      child: saving
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : Text(isEdit ? 'Oʻzgarishlarni saqlash' : 'Eʼlonni joylash'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    final required = label.endsWith('*');
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: maxLines > 1 ? TextInputType.multiline : keyboard,
        maxLines: maxLines,
        maxLength: maxLength,
        enabled: !saving,
        textCapitalization: maxLines > 1 ? TextCapitalization.sentences : TextCapitalization.none,
        decoration: InputDecoration(labelText: label, alignLabelWithHint: maxLines > 1, counterText: ''),
        validator: validator ??
            (value) {
              if (required && (value == null || value.trim().isEmpty)) return 'Bu maydonni toʻldiring';
              if (maxLength != null && (value?.trim().length ?? 0) > maxLength) {
                return '$maxLength belgidan oshmasin';
              }
              return null;
            },
      ),
    );
  }

  Widget _locationSection() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.place_outlined, color: AppColors.primary),
        title: Text(location == null ? 'Xaritadagi joylashuv (ixtiyoriy)' : 'Joylashuv belgilandi'),
        subtitle: Text(
          location == null
              ? 'Eʼlon xaritada koʻrinishi uchun nuqtani belgilang'
              : '${location!.latitude.toStringAsFixed(5)}, ${location!.longitude.toStringAsFixed(5)}',
        ),
        trailing: Wrap(
          children: [
            if (location != null)
              IconButton(
                tooltip: 'Joylashuvni olib tashlash',
                onPressed: saving ? null : () => setState(() => location = null),
                icon: const Icon(Icons.close),
              ),
            IconButton(
              tooltip: 'Xaritada belgilash',
              onPressed: saving
                  ? null
                  : () async {
                      final result = await Navigator.push<LatLng>(
                        context,
                        MaterialPageRoute(builder: (_) => LocationPickerScreen(initial: location)),
                      );
                      if (result != null) setState(() => location = result);
                    },
              icon: const Icon(Icons.map_outlined, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Uy rasmlari ($totalImages/$maxImages)',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text(
          'JPG, PNG yoki WEBP, har biri 10 MB gacha. Birinchi rasm asosiy rasm boʻladi.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: pickingImages || saving || totalImages >= maxImages ? null : pickImages,
          icon: pickingImages
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.add_photo_alternate_outlined),
          label: const Text('Galereyadan rasm tanlash'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
        ),
        if (totalImages > 0) ...[
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalImages,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 140,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final isExisting = index < existingImages.length;
              final Widget image;
              final VoidCallback? onRemove;
              var busy = false;
              if (isExisting) {
                final item = existingImages[index];
                busy = deletingImageIds.contains(item.id);
                image = NetworkImageBox(url: item.url, iconSize: 26);
                onRemove = saving || busy ? null : () => deleteExistingImage(item);
              } else {
                final file = newImages[index - existingImages.length];
                image = FutureBuilder(
                  future: file.readAsBytes(),
                  builder: (context, snapshot) => snapshot.hasData
                      ? Image.memory(snapshot.data!, fit: BoxFit.cover)
                      : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                );
                onRemove = saving ? null : () => setState(() => newImages.remove(file));
              }
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    image,
                    if (index == 0)
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: _tag('Asosiy', AppColors.primary),
                      ),
                    if (!isExisting)
                      Positioned(left: 4, top: 4, child: _tag('Yangi', AppColors.info)),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Material(
                        color: Colors.black54,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onRemove,
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: busy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.close, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _tag(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
      );
}
