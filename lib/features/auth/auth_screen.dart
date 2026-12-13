import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/api_config.dart';
import '../../core/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/app_state.dart';
import '../../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool isLogin = true;
  bool obscurePassword = true;
  bool isLoading = false;
  Map<String, String> serverErrors = {};

  @override
  void initState() {
    super.initState();
    final notice = SessionController.instance.notice;
    if (notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showMessage(context, notice);
        SessionController.instance.notice = null;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String get _phoneDigits => _phoneController.text.replaceAll(RegExp(r'\D'), '');

  Future<void> submit() async {
    setState(() => serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    try {
      final phone = _phoneDigits;
      final password = _passwordController.text;
      if (!isLogin) {
        await ApiService.register(_nameController.text.trim(), phone, password);
      }
      await SessionController.instance.login(phone, password);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => serverErrors = e.fieldErrors);
      _formKey.currentState!.validate();
      showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.home_work_rounded, size: 64, color: AppColors.primary),
                      const SizedBox(height: 16),
                      const Text(
                        'Makon24',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Orzuingizdagi uy shu yerdan boshlanadi',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 32),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('Kirish')),
                          ButtonSegment(value: false, label: Text('Roʻyxatdan oʻtish')),
                        ],
                        selected: {isLogin},
                        showSelectedIcon: false,
                        onSelectionChanged: isLoading
                            ? null
                            : (value) => setState(() {
                                  isLogin = value.first;
                                  serverErrors = {};
                                }),
                      ),
                      const SizedBox(height: 24),
                      if (!isLogin) ...[
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          decoration: const InputDecoration(
                            labelText: 'Toʻliq ismingiz',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 2) return 'Ismingizni kiriting';
                            if (v.trim().length > 100) return 'Ism juda uzun';
                            return serverErrors['fullName'];
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        decoration: const InputDecoration(
                          labelText: 'Telefon raqam',
                          hintText: '+998 90 123 45 67',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) {
                          final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                          if (digits.length != 9 && (digits.length < 12 || digits.length > 15)) {
                            return 'Telefon raqamni toʻgʻri kiriting';
                          }
                          return serverErrors['phone'];
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => isLoading ? null : submit(),
                        decoration: InputDecoration(
                          labelText: 'Parol',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: obscurePassword ? 'Parolni koʻrsatish' : 'Parolni yashirish',
                            onPressed: () => setState(() => obscurePassword = !obscurePassword),
                            icon: Icon(obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.length < 8) {
                            return 'Parol kamida 8 ta belgidan iborat boʻlsin';
                          }
                          if (v.length > 72) return 'Parol 72 belgidan oshmasin';
                          return serverErrors['password'];
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 54,
                        child: FilledButton(
                          onPressed: isLoading ? null : submit,
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isLogin ? 'Kirish' : 'Roʻyxatdan oʻtish',
                                  style: const TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Davom etish orqali foydalanish shartlariga rozilik bildirasiz.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      // Lokal ishlab chiqishda qaysi backendga ulanayotgani ko'rinib tursin.
                      if (kDebugMode) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Server: ${ApiConfig.baseUrl}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
