import 'package:flutter/material.dart';

import '../l10n.dart';
import '../store.dart';
import '../theme.dart';
import '../brand.dart';
import '../widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = true;
  bool pickRole = false;
  String? role;
  String? error;
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  void switchMode() => setState(() {
    register = !register;
    error = null;
  });

  bool busy = false;

  Future<void> submit() async {
    if (busy) return;
    if (register) {
      final err = store.checkRegistration(name.text, email.text, pass.text);
      setState(() {
        error = err;
        if (err == null) pickRole = true;
      });
      return;
    }
    setState(() => busy = true);
    final err = await store.login(email.text, pass.text);
    if (mounted) {
      setState(() {
        busy = false;
        error = err;
      });
    }
  }

  Future<void> finish() async {
    if (busy) return;
    if (role == null) {
      setState(() => error = tr('Выберите, кто вы'));
      return;
    }
    setState(() => busy = true);
    final err = await store.register(name.text, email.text, pass.text, role!);
    if (mounted) {
      setState(() {
        busy = false;
        error = err;
        if (err != null) pickRole = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: pickRole ? _roleStep() : _formStep(),
        ),
      ),
    );
  }

  Widget _formStep() {
    final m = sportMeta['Футбол']!;
    return Center(
      key: ValueKey(register),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BrandHeader(),
            const SizedBox(height: Sp.xxl),
            Text(
              register ? tr('Регистрация') : tr('Вход'),
              style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15),
            ),
            const SizedBox(height: Sp.xl),
            if (register) ...[
              AppField(controller: name, label: tr('Имя')),
              const SizedBox(height: 16),
            ],
            AppField(
              controller: email,
              label: 'Gmail',
              hint: 'name@gmail.com',
              keyboard: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            AppField(controller: pass, label: tr('Пароль'), obscure: true),
            if (error != null) ...[
              const SizedBox(height: 14),
              Text(
                error!,
                style: ts(13, w: FontWeight.w600, c: AppColors.danger),
              ),
            ],
            const SizedBox(height: 28),
            GradBtn(
              text: busy ? tr('Подождите…') : (register ? tr('Продолжить') : tr('Войти')),
              gradient: m.g,
              glow: m.glow,
              onTap: submit,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: Divider(color: AppColors.line, height: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(tr('или'), style: ts(13, c: AppColors.ink2)),
                ),
                const Expanded(child: Divider(color: AppColors.line, height: 1)),
              ],
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: switchMode,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line),
                ),
                child: Text.rich(
                  textAlign: TextAlign.center,
                  TextSpan(
                    text: register ? tr('Уже есть аккаунт? ') : tr('Нет аккаунта? '),
                    style: ts(15, c: AppColors.ink2),
                    children: [
                      TextSpan(
                        text: register ? tr('Войти') : tr('Создать'),
                        style: ts(15, w: FontWeight.w700, c: AppColors.pri),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleStep() {
    return Padding(
      key: const ValueKey('role'),
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: SquareBtn(
              onTap: () => setState(() {
                pickRole = false;
                error = null;
              }),
              child: const Icon(
                Icons.chevron_left_rounded,
                size: 28,
                color: AppColors.ink,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrandHeader(compact: true),
                    const SizedBox(height: Sp.xxl),
                    Text(
                      tr('Кто вы?'),
                      style: ts(34, w: FontWeight.w800, ls: -1, h: 1.08),
                    ),
                    const SizedBox(height: 28),
                    _role(
                      'user',
                      tr('Игрок'),
                      tr('Ищу площадки и бронирую время'),
                      Icons.sports_soccer_rounded,
                    ),
                    const SizedBox(height: 14),
                    _role(
                      'owner',
                      tr('Владелец'),
                      tr('Сдаю площадки и управляю бронями'),
                      Icons.storefront_rounded,
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        error!,
                        style: ts(13, w: FontWeight.w600, c: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: 28),
                    GradBtn(
                      text: busy ? tr('Подождите…') : tr('Готово'),
                      gradient: _roleMeta(role).g,
                      glow: _roleMeta(role).glow,
                      onTap: finish,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  SportMeta _roleMeta(String? value) =>
      sportMeta[value == 'owner' ? 'Теннис' : 'Футбол']!;

  Widget _role(String value, String title, String sub, IconData icon) {
    final on = role == value;
    final rm = _roleMeta(value);
    return GestureDetector(
      onTap: () => setState(() {
        role = value;
        error = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: on ? rm.light : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: on ? rm.color : AppColors.line,
            width: on ? 1.5 : 1,
          ),
          boxShadow: on
              ? [
                  BoxShadow(
                    color: rm.glow,
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                    spreadRadius: -12,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: rm.g,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: rm.glow,
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: Icon(icon, size: 28, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: ts(17, w: FontWeight.w800, c: on ? rm.color : AppColors.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(sub, style: ts(13, c: AppColors.ink2)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                gradient: on ? rm.g : null,
                shape: BoxShape.circle,
                border: on ? null : Border.all(color: AppColors.ink3, width: 1.5),
              ),
              child: on
                  ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
