import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/home/home_shell.dart';
import 'services/app_state.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Makon24App());
  SessionController.instance.restore();
}

class Makon24App extends StatelessWidget {
  const Makon24App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Makon24',
      theme: buildAppTheme(),
      home: const SessionGate(),
    );
  }
}

/// Sessiya holatiga qarab ekranni tanlaydi. Login qilinmagan foydalanuvchi
/// himoyalangan ekranlarga kira olmaydi; logout bo'lganda ochiq sahifalar yopiladi.
class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  final session = SessionController.instance;
  SessionStatus? _lastStatus;

  @override
  void initState() {
    super.initState();
    session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (_lastStatus != session.status) {
      _lastStatus = session.status;
      // Logout/sessiya tugashida ustidagi barcha sahifalarni yopamiz.
      rootNavigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: switch (session.status) {
        SessionStatus.unknown => const _Splash(),
        SessionStatus.unauthenticated => const AuthScreen(key: ValueKey('auth')),
        SessionStatus.authenticated => const HomeShell(key: ValueKey('home')),
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home_work_rounded, size: 64, color: AppColors.primary),
            SizedBox(height: 14),
            Text(
              'Makon24',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.primary),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
