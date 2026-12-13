import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../services/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/property_card.dart';
import 'add_property_screen.dart';
import 'property_details_screen.dart';

/// Joriy foydalanuvchining e'lonlari: ko'rish, tahrirlash, holat, o'chirish.
class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  List<Property> items = [];
  bool loading = true;
  String? error;
  final Set<int> busyIds = {};

  @override
  void initState() {
    super.initState();
    load();
    PropertyEvents.instance.addListener(load);
  }

  @override
  void dispose() {
    PropertyEvents.instance.removeListener(load);
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await ApiService.getMyProperties();
      if (!mounted) return;
      setState(() => items = result);
    } on ApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _create() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
    );
    if (changed == true) PropertyEvents.instance.changed();
  }

  Future<void> _edit(Property item) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddPropertyScreen(existing: item)),
    );
    if (changed == true) PropertyEvents.instance.changed();
  }

  Future<void> _setStatus(Property item, String status) async {
    setState(() => busyIds.add(item.id));
    try {
      await ApiService.updatePropertyStatus(item.id, status);
      if (mounted) showMessage(context, 'Holat yangilandi: ${Labels.propertyStatus(status)}');
      PropertyEvents.instance.changed();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => busyIds.remove(item.id));
    }
  }

  Future<void> _remove(Property item) async {
    final ok = await confirmDialog(
      context,
      title: 'Eʼlonni oʻchirish',
      message: '"${item.title}" eʼlonini, uning rasmlari va murojaatlarini oʻchirmoqchimisiz?',
      confirmLabel: 'Oʻchirish',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => busyIds.add(item.id));
    try {
      await ApiService.deleteProperty(item.id);
      if (mounted) showMessage(context, 'Eʼlon oʻchirildi');
      PropertyEvents.instance.changed();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => busyIds.remove(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading && items.isEmpty) {
      body = const LoadingView(message: 'Eʼlonlaringiz yuklanmoqda...');
    } else if (error != null && items.isEmpty) {
      body = ErrorView(message: error!, onRetry: load);
    } else if (items.isEmpty) {
      body = EmptyView(
        icon: Icons.real_estate_agent_outlined,
        title: 'Sizda hozircha eʼlonlar yoʻq',
        subtitle: 'Birinchi eʼloningizni joylashtiring.',
        actionLabel: 'Eʼlon joylash',
        onAction: _create,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: load,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = items[index];
            final busy = busyIds.contains(item.id);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: PropertyListTile(
                  property: item,
                  onTap: () => openPropertyDetails(context, item),
                  footer: Column(
                    children: [
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.images.length} ta rasm · ${Formatters.date(item.createdAt)}',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                          ),
                          if (busy)
                            const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                  width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                            )
                          else ...[
                            TextButton.icon(
                              onPressed: () => _edit(item),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text('Tahrirlash'),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Boshqa amallar',
                              onSelected: (value) =>
                                  value == 'delete' ? _remove(item) : _setStatus(item, value),
                              itemBuilder: (_) => [
                                for (final entry in Labels.propertyStatuses.entries)
                                  if (entry.key != item.status)
                                    PopupMenuItem(value: entry.key, child: Text('Holat: ${entry.value}')),
                                const PopupMenuDivider(),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Oʻchirish', style: TextStyle(color: AppColors.danger)),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mening eʼlonlarim'),
        actions: [
          IconButton(tooltip: 'Yangilash', onPressed: loading ? null : load, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: items.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'my-add',
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: const Text('Yangi eʼlon'),
            ),
      body: body,
    );
  }
}
