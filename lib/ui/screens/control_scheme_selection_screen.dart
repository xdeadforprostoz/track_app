import 'package:flutter/material.dart';
import '../../rc/control_schemes.dart';
import 'drive/rc_drive_screen.dart';
import '../widgets/rc_controls.dart';

/// Настройка превью — меняй числа под себя
const _prevJoySize = 90.0;
const _prevKnobFactor = 0.25;

const _prevArrowSize = 54.0;
const _prevArrowBlur = 7.0;
const _prevArrowOpacity = 0.16;

const _prevPedalBrakeSize = Size(56, 72);
const _prevPedalGasSize   = Size(100, 66);
const _prevPedalBlur = 7.0;
const _prevPedalOpacity = 0.16;

class ControlSchemeSelectionScreen extends StatelessWidget {
  final String defaultUrl;
  final String defaultHost;
  final int defaultPort;
  const ControlSchemeSelectionScreen({
    super.key,
    this.defaultUrl = 'http://192.168.0.158',
    this.defaultHost = '192.168.0.158',
    this.defaultPort = 52105,
  });

  void _open(BuildContext ctx, RcControlScheme s) {
    Navigator.of(ctx).push(MaterialPageRoute(
      builder: (_) => RcDriveScreen(
        scheme: s,
        url: defaultUrl,
        host: defaultHost,
        port: defaultPort,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cardDeco = BoxDecoration(
      color: const Color(0xFF4B4F52),
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 12, offset: Offset(0, 6))],
    );

    // ВАЖНО: Больше НИКАКИХ портретных локов/обёрток здесь.
    return Scaffold(
      backgroundColor: const Color(0xFF55595D),
      appBar: AppBar(title: const Text('Выберите управление'), backgroundColor: Colors.black87),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (ctx, c) {
            final isWide = c.maxWidth > 680;
            final grid = SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWide ? 3 : 1,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.55,
            );
            return GridView(
              gridDelegate: grid,
              children: [
                // 1) 2 джойстика
                InkWell(
                  onTap: () => _open(context, RcControlScheme.twoJoysticks),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: cardDeco,
                    padding: const EdgeInsets.all(0),
                    child: Stack(children: [
                      const Positioned.fill(child: _BgGradient()),
                      Align(
                        alignment: const Alignment(-0.9, 0.55),
                        child: JoystickGreen.preview(
                          axis: JoystickAxis.vertical,
                          size: _prevJoySize,
                          knobFactor: _prevKnobFactor,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0.9, 0.55),
                        child: JoystickGreen.preview(
                          axis: JoystickAxis.horizontal,
                          size: _prevJoySize,
                          knobFactor: _prevKnobFactor,
                        ),
                      ),
                      const Positioned(left: 16, bottom: 12, child: _CardTitle('2 джойстика')),
                    ]),
                  ),
                ),
                // 2) Педали + стрелки
                InkWell(
                  onTap: () => _open(context, RcControlScheme.pedalsArrows),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: cardDeco,
                    padding: const EdgeInsets.all(0),
                    child: Stack(children: [
                      const Positioned.fill(child: _BgGradient()),
                      Align(
                        alignment: const Alignment(-0.92, -0.05),
                        child: PedalMetal.preview(
                          reverse: true,
                          size: _prevPedalBrakeSize,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(-0.70, 0.28),
                        child: PedalMetal.preview(
                          size: _prevPedalGasSize,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0.85, 0.50),
                        child: ArrowsGreen.preview(
                          buttonSize: _prevArrowSize,
                          shadowBlur: _prevArrowBlur,
                          shadowOpacity: _prevArrowOpacity,
                        ),
                      ),
                      const Positioned(left: 16, bottom: 12, child: _CardTitle('Педали + стрелки')),
                    ]),
                  ),
                ),
                // 3) Педали + джойстик
                InkWell(
                  onTap: () => _open(context, RcControlScheme.pedalsJoystick),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: cardDeco,
                    padding: const EdgeInsets.all(0),
                    child: Stack(children: [
                      const Positioned.fill(child: _BgGradient()),
                      Align(
                        alignment: const Alignment(-0.92, -0.05),
                        child: PedalMetal.preview(
                          reverse: true,
                          size: _prevPedalBrakeSize,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(-0.70, 0.28),
                        child: PedalMetal.preview(
                          size: _prevPedalGasSize,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0.9, 0.52),
                        child: JoystickGreen.preview(
                          axis: JoystickAxis.horizontal,
                          size: _prevJoySize,
                          knobFactor: _prevKnobFactor,
                        ),
                      ),
                      const Positioned(left: 16, bottom: 12, child: _CardTitle('Педали + джойстик')),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String text;
  const _CardTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 16,
        shadows: [Shadow(color: Colors.black, blurRadius: 6)],
      ),
    );
  }
}

class _BgGradient extends StatelessWidget {
  const _BgGradient();
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0x11404040), Color(0x00000000)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }
}
