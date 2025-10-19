import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Адаптация под нижнюю жестовую панель / системную навигацию
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    const baseBottomPad = 14.0;
    final adaptiveBottom = bottomInset > baseBottomPad ? bottomInset : baseBottomPad;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          top: false,      // immersive-режим: статус-бар скрыт
          bottom: false,   // низ контролируем вручную
          child: Padding(
            padding: EdgeInsets.fromLTRB(10, 8, 10, adaptiveBottom),
            child: Column(
              children: [
                // Header
                Row(
                  children: const [
                    _BackButton(),
                    SizedBox(width: 10),
                    Expanded(child: _HeaderPill()),
                  ],
                ),
                const SizedBox(height: 12),

                // Список настроек
                Expanded(
                  child: ListView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 12),
                    children: const [
                      _SettingsTile(
                        iconPath: 'assets/settings/ic_email.png',
                        title: 'Изменить почту',
                      ),
                      _SettingsTile(
                        iconPath: 'assets/settings/ic_phone.png',
                        title: 'Изменить номер телефона',
                      ),
                      _SettingsTile(
                        iconPath: 'assets/settings/ic_language.png',
                        title: 'Выбрать язык',
                        materialFallback: Icons.language_rounded,
                      ),
                      _SettingsTile(
                        iconPath: 'assets/settings/ic_gamepad.png',
                        title: 'Настройки управления',
                      ),
                      _SettingsTile(
                        iconPath: 'assets/settings/ic_scales.png',
                        title: 'Пользовательское соглашение',
                      ),
                      _SettingsTile(
                        iconPath: 'assets/settings/ic_book.png',
                        title: 'Условия использования',
                      ),
                      _SettingsTile(
                        iconPath: 'assets/settings/ic_help.png',
                        title: 'Помощь',
                      ),
                    ],
                  ),
                ),

                // Кнопка «Выход»
                GestureDetector(
                  onTap: () {
                    // TODO: тут логика логаута; пока возвращаемся назад
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    height: 56,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD31C),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x80FFD31C),
                          blurRadius: 18,
                          spreadRadius: 1.5,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Выход',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────── Header / Back ───────────────

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0x332D2F33),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Center(
          child: Image.asset(
            'assets/profile/ic_back.png',
            width: 22,
            height: 22,
            color: const Color(0xFFD0D0D0),
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.arrow_back_rounded, color: Colors.white70, size: 22),
          ),
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E3236), Color(0xFF232629)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD31C), width: 3),
        boxShadow: const [
          BoxShadow(color: Color(0x80FFD31C), blurRadius: 14, spreadRadius: 1, offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: const Text(
        'Настройки',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ─────────────── Плитка ───────────────

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.iconPath,
    required this.title,
    this.onTap,
    this.materialFallback,
  });

  final String iconPath;
  final String title;
  final VoidCallback? onTap;
  final IconData? materialFallback;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFF53565B),
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(color: Colors.black54, blurRadius: 12, offset: Offset(0, 6)),
            ],
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap ?? () {},
            child: SizedBox(
              height: 68,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    _IconOrFallback(path: iconPath, fallback: materialFallback),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.chevron_right_rounded, size: 28, color: Color(0xFFFFD31C)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconOrFallback extends StatelessWidget {
  const _IconOrFallback({required this.path, this.fallback});
  final String path;
  final IconData? fallback;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: 30,
      height: 30,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) {
        if (fallback != null) {
          return Icon(fallback, size: 30, color: const Color(0xFFFFD31C));
        }
        return const Icon(Icons.image_not_supported_outlined, color: Colors.white38);
      },
    );
  }
}
