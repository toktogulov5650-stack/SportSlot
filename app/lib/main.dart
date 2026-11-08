import 'dart:async';

import 'package:flutter/material.dart';

import 'owner/owner_shell.dart';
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
    final m = sportMeta['Футбол']!;
    return Scaffold(
      body: Center(
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: m.g,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: m.glow,
                blurRadius: 30,
                offset: const Offset(0, 16),
                spreadRadius: -8,
              ),
            ],
          ),
          child: const Icon(Icons.sports_soccer_rounded,
              color: Colors.white, size: 38),
        ),
      ),
    );
  }
}
