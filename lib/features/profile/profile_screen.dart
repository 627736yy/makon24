import 'package:flutter/material.dart';

import '../../core/api_config.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../services/api_service.dart';
import '../../services/app_state.dart';
import '../../widgets/common.dart';
import '../favorites/favorites_screen.dart';
import '../inquiries/inquiries_screen.dart';
import '../properties/add_property_screen.dart';
import '../properties/my_properties_screen.dart';

/// Profil: foydalanuvchi ma'lumotlari, ism tahriri, bo'limlar va chiqish.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final session = SessionController.instance;
    final controller = TextEditingController(text: session.user?.fullName ?? '');
    final formKey = GlobalKey<FormState>();
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ismni oʻzgartirish'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Toʻliq ism'),
            validator: (v) {
              final text = v?.trim() ?? '';
              if (text.length < 2) return 'Ism kamida 2 ta belgidan iborat boʻlsin';
              if (text.length > 100) return 'Ism juda uzun';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Bekor qilish')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
    if (newName == null || !context.mounted) return;
    try {
      final updated = await ApiService.updateProfile(newName);
      session.updateUser(updated);
      if (context.mounted) showMessage(context, 'Profil yangilandi');
    } on ApiException catch (e) {
      if (context.mounted) showMessage(context, e.message);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Chiqish',
      message: 'Hisobingizdan chiqmoqchimisiz?',
      confirmLabel: 'Chiqish',
      destructive: true,
    );
    if (ok) await SessionController.instance.logout();
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionController.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListenableBuilder(
        listenable: Listenable.merge([session, InquiryBadgeController.instance]),
        builder: (context, _) {
          final user = session.user;
          final newCount = InquiryBadgeController.instance.newCount;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 32,
                                backgroundColor: AppColors.primarySoft,
                                child: Text(
                                  user == null || user.initials.isEmpty ? '?' : user.initials,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(user?.fullName ?? '',
                                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(Formatters.phone(user?.phone),
                                        style: const TextStyle(color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Ismni oʻzgartirish',
                                onPressed: () => _editName(context),
                                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _tile(
                        icon: Icons.add_home_outlined,
                        title: 'Yangi eʼlon joylash',
                        onTap: () async {
                          final created = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
                          );
                          if (created == true) PropertyEvents.instance.changed();
                        },
                      ),
                      _tile(
                        icon: Icons.real_estate_agent_outlined,
                        title: 'Mening eʼlonlarim',
                        subtitle: 'Koʻrish, tahrirlash, holat va oʻchirish',
                        onTap: () => _push(context, const MyPropertiesScreen()),
                      ),
                      _tile(
                        icon: Icons.forum_outlined,
                        title: 'Murojaatlar',
                        subtitle: newCount > 0
                            ? '$newCount ta yangi murojaat'
                            : 'Kelgan va yuborilgan murojaatlar',
                        badge: newCount,
                        onTap: () => _push(context, const InquiriesScreen()),
                      ),
                      _tile(
                        icon: Icons.favorite_border,
                        title: 'Sevimlilar',
                        onTap: () => _push(context, const FavoritesScreen()),
                      ),
                      const SizedBox(height: 12),
                      _tile(
                        icon: Icons.info_outline,
                        title: 'Ilova haqida',
                        subtitle: 'Makon24 · Server: ${ApiConfig.baseUrl}',
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'Makon24',
                          applicationVersion: '1.0.0',
                          applicationIcon: const Icon(Icons.home_work_rounded, color: AppColors.primary, size: 40),
                          children: [
                            const Text('Koʻchmas mulk eʼlonlari platformasi.'),
                            const SizedBox(height: 8),
                            Text('API manzili: ${ApiConfig.baseUrl}'),
                            const SizedBox(height: 8),
                            const Text('Xarita: © OpenStreetMap hissadorlari'),
                          ],
                        ),
                      ),
                      _tile(
                        icon: Icons.logout,
                        title: 'Chiqish',
                        color: AppColors.danger,
                        onTap: () => _logout(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    String? subtitle,
    int badge = 0,
    Color color = AppColors.primary,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          leading: Badge(
            isLabelVisible: badge > 0,
            label: Text('$badge'),
            child: Icon(icon, color: color),
          ),
          title: Text(title, style: TextStyle(color: color == AppColors.danger ? color : null)),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
