import 'dart:async';

import 'package:flutter/material.dart';

import 'owner/owner_shell.dart';
import 'brand.dart';
import 'screens/auth.dart';
import 'shell.dart';
import 'store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SportSlotApp());
  unawaited(store.load());
}

class SportSlotApp extends StatelessWidget {
  const SportSlotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SportSlot',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFF1F2F7),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ClipRect(child: child),
          ),
        ),
      ),
      home: const _RoleGate(),
    );
  }
}

class _RoleGate extends StatelessWidget {
  const _RoleGate();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.booting) return const _Splash();
        final u = store.me;
        if (u == null) return const AuthScreen();
        return u.isOwner ? const OwnerShell() : const Shell();
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, k, child) => Opacity(
            opacity: k,
            child: Transform.scale(scale: 0.88 + 0.12 * k, child: child),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrandMark(size: 96),
              SizedBox(height: Sp.l),
              BrandWordmark(size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
