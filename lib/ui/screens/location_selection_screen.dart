import 'package:flutter/material.dart';
import '../widgets/app_background.dart';
import '/app_router.dart'; // для имени роута

class LocationSelectionScreen extends StatelessWidget {
  const LocationSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // адаптация под нижнюю жестовую панель / home indicator
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final adaptiveBottom = bottomInset > 12 ? bottomInset : 12.0;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(10, 8, 10, adaptiveBottom),
            child: Column(
              children: const [
                _TopBar(),
                SizedBox(height: 16),
                Expanded(child: _LocationsList()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===================== Header / Back =====================

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final pillH = w.clamp(280, 500) / 8.0; // адаптивная высота плашки

    return Row(
      children: [
        const _BackButton(),
        const SizedBox(width: 10),
        Expanded(
          child: _HeaderPill(height: pillH),
        ),
      ],
    );
  }
}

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
          child: _SafeAsset(
            path: 'assets/profile/ic_back.png',
            width: 22,
            height: 22,
            color: const Color(0xFFD0D0D0),
          ),
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({this.height = 60});
  final double height;

  @override
  Widget build(BuildContext context) {
    final fs = (height * 0.42).clamp(22, 36).toDouble();
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E3236), Color(0xFF232629)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF21C7FF), width: 3.5),
        boxShadow: const [
          BoxShadow(color: Color(0x8021C7FF), blurRadius: 18, spreadRadius: 2, offset: Offset(0, 3)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'Локации',
        style: TextStyle(
          color: Colors.white,
          fontSize: fs,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          height: 1.0,
        ),
      ),
    );
  }
}

// ===================== Список локаций =====================

class _LocationsList extends StatelessWidget {
  const _LocationsList();

  @override
  Widget build(BuildContext context) {
    final items = List.generate(1, (i) => i + 1);

    return ListView.separated(
      clipBehavior: Clip.none, // не обрезаем тени карточек
      padding: const EdgeInsets.only(bottom: 0),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        final locName = 'Дом, Милый дом';

        return _LocationCard(
          title: '$locName (Нажмите, что бы узнать подробнее)',
          onTap: () => Navigator.of(context).pushNamed(
            AppRouter.carSelection,
            arguments: locName,
          ),
          path: 'assets/locations/location_1.png',
          altPath: 'assets/home/promo.jpg',
        );
      },
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.title,
    required this.path,
    this.altPath,
    this.onTap,
  });

  final String title;
  final String path;
  final String? altPath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = 20.0;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

    return Material(
      elevation: 12,
      shadowColor: Colors.black54,
      shape: shape,
      clipBehavior: Clip.antiAlias, // чтобы контент и ripple были по радиусу
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final aspect = 16 / 10; // 1.6 ширины к 1 высоты
            final height = constraints.maxWidth / aspect;

            return SizedBox(
              height: height,
              width: constraints.maxWidth,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _SafeAsset(
                      path: path,
                      altPath: altPath,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xCC6E7279),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ===================== SafeAsset =====================

class _SafeAsset extends StatelessWidget {
  const _SafeAsset({
    required this.path,
    this.altPath,
    this.width,
    this.height,
    this.fit,
    this.color,
  });

  final String path;
  final String? altPath;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      color: color,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) {
        if (altPath != null) {
          return Image.asset(
            altPath!,
            width: width,
            height: height,
            fit: fit,
            color: color,
            filterQuality: FilterQuality.high,
          );
        }
        return SizedBox(width: width, height: height);
      },
    );
  }
}
