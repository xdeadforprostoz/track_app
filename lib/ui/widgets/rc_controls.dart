import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Пути к ассетам
const _kJoyBgVert  = 'assets/controls/joy_bg_vert.png';
const _kJoyBgHor   = 'assets/controls/joy_bg_hor.png';
const _kKnobPng    = 'assets/controls/joy_knob.png';   // зелёный круг
const _kPedalBrake = 'assets/controls/pedal_brake.png';
const _kPedalGas   = 'assets/controls/pedal_gas.png';
const _kArrowLeft  = 'assets/controls/arrow_left.png';
const _kArrowRight = 'assets/controls/arrow_right.png';

/// ========== JOYSTICK ==========
enum JoystickAxis { free, horizontal, vertical }

class JoystickGreen extends StatefulWidget {
  final void Function(double dx, double dy) onChanged;
  final JoystickAxis axis;

  /// Явный размер джойстика (квадрат). Если null — займет доступную ширину.
  final double? size;

  /// Диаметр ручки как доля диаметра джойстика (0..1). Реком. 0.35–0.55
  final double knobFactor;

  /// Доля радиуса ручки, на которую можно «вылезти» за край.
  /// 0.0 = не вылезает; 0.5 = максимум до центра ручки; 1.0 = можно полностью.
  final double overhang;

  /// Отступ от края фона (доля диаметра), чтобы ручка не «липла» к бортику.
  final double edgePaddingFactor;

  const JoystickGreen({
    super.key,
    required this.onChanged,
    this.axis = JoystickAxis.free,
    this.size,
    this.knobFactor = 0.5,     // по умолчанию ручка 50% от диаметра
    this.overhang = 0.5,       // по ТЗ: максимум до центра
    this.edgePaddingFactor = 0.02,
  });

  /// Превью-режим (без коллбеков) — удобно для карточек.
  const JoystickGreen.preview({
    super.key,
    this.axis = JoystickAxis.free,
    this.size = 110,
    this.knobFactor = 0.52,
    this.overhang = 0.5,
    this.edgePaddingFactor = 0.02,
  }) : onChanged = _noop;
  static void _noop(double _, double __) {}

  @override
  State<JoystickGreen> createState() => _JoystickGreenState();
}

class _JoystickGreenState extends State<JoystickGreen> {
  Offset _pos = Offset.zero; // нормализовано [-1..1]

  void _update(Offset local, Size size) {
    final knobR = _knobRadius(size);
    final pad   = size.shortestSide * widget.edgePaddingFactor;

    // Радиус хода центра ручки:
    // ringR - pad - knobR*(1 - overhang)
    final ringR = size.shortestSide / 2;
    double radius = ringR - pad - knobR * (1 - widget.overhang.clamp(0.0, 1.0));
    if (radius < 4) radius = 4; // на всякий случай — минимальный ход

    final center = Offset(size.width / 2, size.height / 2);
    var d = local - center;
    if (d.distance > radius) d = d / d.distance * radius;

    var nx = d.dx / radius;
    var ny = d.dy / radius;
    if (widget.axis == JoystickAxis.horizontal) ny = 0;
    if (widget.axis == JoystickAxis.vertical) nx = 0;

    setState(() => _pos = Offset(nx, ny));
    widget.onChanged(nx, ny);
  }

  void _reset() {
    setState(() => _pos = Offset.zero);
    widget.onChanged(0, 0);
  }

  // слегка клампим, чтобы не ломать геометрию
  double _knobRadius(Size s) =>
      s.shortestSide * (widget.knobFactor.clamp(0.25, 0.7) / 2);

  String get _bg =>
      widget.axis == JoystickAxis.horizontal ? _kJoyBgHor : _kJoyBgVert;

  @override
  Widget build(BuildContext context) {
    final child = LayoutBuilder(builder: (ctx, c) {
      final size = Size(c.maxWidth, c.maxHeight);
      final knobR = _knobRadius(size);
      final pad   = size.shortestSide * widget.edgePaddingFactor;
      final ringR = size.shortestSide / 2;
      double radius = ringR - pad - knobR * (1 - widget.overhang.clamp(0.0, 1.0));
      if (radius < 4) radius = 4;

      // ВСЕГДА используем PNG-ручку (никаких альтернативных ассетов)
      final knob = _KnobImage(radius: knobR);

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (e) => _update(e.localPosition, size),
        onPanUpdate: (e) => _update(e.localPosition, size),
        onPanEnd: (_) => _reset(),
        onPanCancel: _reset,
        child: Stack(
          clipBehavior: Clip.none, // не обрезаем половину ручки за краем
          children: [
            Positioned.fill(
              child: Image.asset(_bg, fit: BoxFit.contain, filterQuality: FilterQuality.high),
            ),
            Positioned(
              left: size.width  / 2 + _pos.dx * radius - knobR,
              top:  size.height / 2 + _pos.dy * radius - knobR,
              width: knobR * 2,
              height: knobR * 2,
              child: knob,
            ),
          ],
        ),
      );
    });

    return widget.size != null
        ? SizedBox(width: widget.size, height: widget.size, child: child)
        : AspectRatio(aspectRatio: 1, child: child);
  }
}

class _KnobImage extends StatefulWidget {
  final double radius;
  const _KnobImage({required this.radius});
  @override
  State<_KnobImage> createState() => _KnobImageState();
}

class _KnobImageState extends State<_KnobImage> {
  bool _p = false;
  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _p = true),
      onPointerUp:   (_) => setState(() => _p = false),
      onPointerCancel: (_) => setState(() => _p = false),
      child: AnimatedScale(
        scale: _p ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: Image.asset(
          _kKnobPng,                 // жёстко твой PNG
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

/// ========== PEDAL ==========
class PedalMetal extends StatefulWidget {
  final ValueChanged<double> onValue; // 0..1
  final bool reverse; // тормоз (рычаг сверху)
  final Size? size;   // явный размер

  const PedalMetal({
    super.key,
    required this.onValue,
    this.reverse = false,
    this.size,
  });

  const PedalMetal.preview({
    super.key,
    this.reverse = false,
    this.size = const Size(56, 80),
  }) : onValue = _noop1;
  static void _noop1(double _) {}

  @override
  State<PedalMetal> createState() => _PedalMetalState();
}

class _PedalMetalState extends State<PedalMetal> {
  double _v = 0; // 0..1
  bool _p = false;

  String get _asset => widget.reverse ? _kPedalBrake : _kPedalGas;

  void _emit(double v) {
    v = v.clamp(0.0, 1.0);
    if (v == _v) return;
    setState(() => _v = v);
    widget.onValue(v);
  }

  @override
  Widget build(BuildContext context) {
    final content = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) { setState(() => _p = true); _emit(1); },
      onTapUp:   (_) { setState(() => _p = false); _emit(0); },
      onTapCancel: () { setState(() => _p = false); _emit(0); },
      onPanStart: (d){ setState(() => _p = true); },
      onPanUpdate: (d){
        final box = context.findRenderObject() as RenderBox;
        final dy = box.globalToLocal(d.globalPosition).dy;
        final h  = box.size.height;
        final v = 1 - (dy / h);
        _emit(v);
      },
      onPanEnd: (_) { setState(() => _p = false); _emit(0); },
      onPanCancel: () { setState(() => _p = false); _emit(0); },
      child: AnimatedScale(
        scale: _p ? 0.96 : 1,
        duration: const Duration(milliseconds: 90),
        child: Image.asset(_asset, fit: BoxFit.contain, filterQuality: FilterQuality.high),
      ),
    );

    if (widget.size != null) {
      return SizedBox(width: widget.size!.width, height: widget.size!.height, child: content);
    }
    return FittedBox(child: SizedBox(width: 70, height: widget.reverse ? 110 : 70, child: content));
  }
}

/// ========== ARROWS ==========
class ArrowsGreen extends StatelessWidget {
  final ValueChanged<bool> onLeft, onRight;
  final double buttonSize;
  final double shadowBlur;
  final double shadowOpacity;

  const ArrowsGreen({
    super.key,
    required this.onLeft,
    required this.onRight,
    this.buttonSize = 56,
    this.shadowBlur = 8,
    this.shadowOpacity = 0.18,
  });

  const ArrowsGreen.preview({
    super.key,
    this.buttonSize = 56,
    this.shadowBlur = 8,
    this.shadowOpacity = 0.18,
  })  : onLeft = _noopB, onRight = _noopB;
  static void _noopB(bool _) {}

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _ArrowBtn(asset: _kArrowLeft, onHold: onLeft, size: buttonSize, blur: shadowBlur, opacity: shadowOpacity),
      const SizedBox(width: 12),
      _ArrowBtn(asset: _kArrowRight, onHold: onRight, size: buttonSize, blur: shadowBlur, opacity: shadowOpacity),
    ]);
  }
}

class _ArrowBtn extends StatefulWidget {
  final String asset; final ValueChanged<bool> onHold;
  final double size, blur, opacity;
  const _ArrowBtn({required this.asset, required this.onHold, required this.size, required this.blur, required this.opacity});
  @override
  State<_ArrowBtn> createState() => _ArrowBtnState();
}
class _ArrowBtnState extends State<_ArrowBtn> {
  bool _p = false;
  void _set(bool v) { if (_p == v) return; setState(() => _p = v); widget.onHold(v); }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp:   (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _p ? 0.96 : 1,
        duration: const Duration(milliseconds: 90),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [ BoxShadow(
              color: Colors.black.withOpacity(_p ? widget.opacity * .7 : widget.opacity),
              blurRadius: widget.blur, offset: const Offset(0, 6),
            )],
          ),
          child: SizedBox.square(
            dimension: widget.size,
            child: Image.asset(widget.asset, fit: BoxFit.contain, filterQuality: FilterQuality.high),
          ),
        ),
      ),
    );
  }
}
