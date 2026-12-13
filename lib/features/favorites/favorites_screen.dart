import 'package:flutter/material.dart';

import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../services/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/property_card.dart';
import '../properties/property_details_screen.dart';

/// Sevimli e'lonlar — serverda akkauntga bog'langan, qayta kirganda saqlanadi.
class FavoritesScreen extends StatefulWidget {
  final VoidCallback? onBrowse;

  const FavoritesScreen({super.key, this.onBrowse});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final favorites = FavoritesController.instance;
  List<Property> items = [];
  bool loading = true;
  String? error;
  int _loadedVersion = -1;

  @override
  void initState() {
    super.initState();
    load();
    favorites.addListener(_onFavoritesChanged);
    PropertyEvents.instance.addListener(load);
  }

  @override
  void dispose() {
    favorites.removeListener(_onFavoritesChanged);
    PropertyEvents.instance.removeListener(load);
    super.dispose();
  }

  void _onFavoritesChanged() {
    // Server tasdiqlagan o'zgarish bo'lsa qayta yuklaymiz; optimistik holatda ro'yxatdan yashiramiz.
    if (favorites.version != _loadedVersion) {
      load();
    } else if (mounted) {
      setState(() {});
    }
  }

  Future<void> load() async {
    final version = favorites.version;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await ApiService.getFavorites();
      if (!mounted) return;
      setState(() {
        items = result;
        _loadedVersion = version;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = items.where((p) => favorites.isFavorite(p.id) || favorites.isPending(p.id)).toList();

    Widget body;
    if (loading && items.isEmpty) {
      body = const LoadingView();
    } else if (error != null && items.isEmpty) {
      body = ErrorView(message: error!, onRetry: load);
    } else if (visible.isEmpty) {
      body = EmptyView(
        icon: Icons.favorite_border,
        title: 'Sevimlilar hozircha boʻsh',
        subtitle: 'Yoqtirgan eʼlonlaringizni yurakcha orqali saqlang — ular akkauntingizda saqlanadi.',
        actionLabel: widget.onBrowse == null ? null : 'Eʼlonlarni koʻrish',
        onAction: widget.onBrowse,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: load,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: visible.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final p = visible[index];
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: PropertyListTile(
                  property: p,
                  onTap: () => openPropertyDetails(context, p),
                  trailing: FavoriteButton(propertyId: p.id, filledBackground: false),
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sevimli eʼlonlar'),
        actions: [
          IconButton(tooltip: 'Yangilash', onPressed: loading ? null : load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: body,
    );
  }
}
