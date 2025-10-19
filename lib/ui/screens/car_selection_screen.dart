import 'package:flutter/material.dart';
import '../widgets/app_background.dart';
import 'control_scheme_selection_screen.dart';

class CarSelectionScreen extends StatelessWidget {
  const CarSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final routeArg = ModalRoute.of(context)?.settings.arguments;
    final locationTitle =
        (routeArg is String && routeArg.isNotEmpty) ? routeArg : 'Локация "Дом, Милый Дом"';

    final systemBottom = MediaQuery.of(context).viewPadding.bottom;
    const minBottomReserve = 12.0;
    final adaptiveBottom = systemBottom > 0 ? systemBottom : minBottomReserve;
    const topPad = 8.0;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: AppBackground(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, topPad, 10, 0),
            child: Column(
              children: [
                Row(
                  children: [
                    _BackButton(onTap: () => Navigator.of(context).maybePop()),
                    const SizedBox(width: 10),
                    Expanded(child: _HeaderPill(text: locationTitle)),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: adaptiveBottom),
                    child: const _CarsList(),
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
  const _BackButton({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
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
  const _HeaderPill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E3236), Color(0xFF232629)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4FF3B), width: 3),
        boxShadow: const [
          BoxShadow(color: Color(0x80E4FF3B), blurRadius: 12, spreadRadius: 1, offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 0.2),
      ),
    );
  }
}

// ─────────────── Список машин ───────────────
class _CarsList extends StatelessWidget {
  const _CarsList();

  @override
  Widget build(BuildContext context) {
    // Оставляем только одну машинку
    final data = <_CarData>[
      _CarData(
        title: 'CAR',
        image: 'assets/cars/car_blue.png',
        available: true,
        host: '192.168.0.158:9081/',
        port: 52105,
        url: 'http://192.168.0.158:9081/',
      ),
    ];

    return ListView.separated(
      clipBehavior: Clip.none, // тени не обрезаются краями списка
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: data.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _CarTile(car: data[i]),
    );
  }
}

class _CarData {
  _CarData({
    required this.title,
    required this.image,
    required this.available,
    required this.host,
    required this.port,
    required this.url,
    this.eta,
  });

  final String title;
  final String image;
  final bool available;
  final String host; // UDP host
  final int port; // UDP port
  final String url; // MJPEG URL
  final String? eta;
}

class _CarTile extends StatelessWidget {
  const _CarTile({required this.car});
  final _CarData car;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return Material(
      color: const Color(0xFF50545A),
      elevation: 10, // стабильная тень при скролле
      shadowColor: Colors.black54,
      shape: shape,
      clipBehavior: Clip.antiAlias, // клипы и инк-разливы по радиусу
      child: InkWell(
        onTap: () {
          if (!car.available) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Машинка сейчас занята')));
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ControlSchemeSelectionScreen(
                defaultUrl: car.url,
                defaultHost: car.host,
                defaultPort: car.port,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // превью
              Container(
                width: 78,
                height: 78,
                decoration:
                    BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.all(6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _SafeAsset(path: car.image, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 10),
              // Текст
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(car.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.4)),
                    const SizedBox(height: 8),
                    Row(children: const [
                      _SafeAsset(path: 'assets/home/badge_coin.png', width: 18, height: 18),
                      SizedBox(width: 6),
                      Text('10 / 10 мин.',
                          style:
                              TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                    ]),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Правый столбец
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!car.available && car.eta != null)
                    Text(car.eta!,
                        style:
                            const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  _ActionBadge(available: car.available),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBadge extends StatelessWidget {
  const _ActionBadge({required this.available});
  final bool available;

  @override
  Widget build(BuildContext context) {
    if (available) {
      return Container(
        width: 44,
        height: 32,
        decoration:
            BoxDecoration(color: const Color(0x552A2B2E), borderRadius: BorderRadius.circular(10)),
        child: const Center(
          child: _SafeAsset(
            path: 'assets/cars/ic_arrow_green.png',
            width: 22,
            height: 22,
            color: Color(0xFF6CE05D),
            fallbackIcon: Icons.arrow_forward_rounded,
          ),
        ),
      );
    } else {
      return Container(
        width: 34,
        height: 34,
        decoration:
            BoxDecoration(color: const Color(0x552A2B2E), borderRadius: BorderRadius.circular(10)),
        child: const Center(
          child: _SafeAsset(
            path: 'assets/cars/ic_cross_red.png',
            width: 22,
            height: 22,
            color: Color(0xFFE25A5A),
            fallbackIcon: Icons.close_rounded,
          ),
        ),
      );
    }
  }
}

// ─────────────── SafeAsset ───────────────
class _SafeAsset extends StatelessWidget {
  const _SafeAsset({
    required this.path,
    this.altPath,
    this.width,
    this.height,
    this.fit,
    this.color,
    this.fallbackIcon,
  });

  final String path;
  final String? altPath;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Color? color;
  final IconData? fallbackIcon;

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
        if (fallbackIcon != null) {
          return Icon(fallbackIcon, size: (width ?? height ?? 24) * 0.9, color: color ?? Colors.white);
        }
        return const SizedBox.shrink();
      },
    );
  }
}
