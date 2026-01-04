import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../widgets/app_background.dart';

/// Оставил enum здесь, чтобы не ломать передачу аргументов через Navigator.
/// Позже можно вынести в отдельный файл.
enum AuthCodeMode { login, register, resetPassword }

class ConfirmCodeScreen extends StatelessWidget {
  const ConfirmCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: AppBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: (size.width * 0.92).clamp(300.0, 620.0),
              maxHeight: size.height * 0.92,
            ),
            child: const _ConfirmPanel(),
          ),
        ),
      ),
    );
  }
}

class _ConfirmPanel extends StatelessWidget {
  const _ConfirmPanel();

  static const _panelColor = Color(0xFF101314);
  static const _titleLime = Color(0xFFB7FF32);
  static const _inputFill = Color(0xFFB7DDA6);
  static const _inputText = Color(0xFF8DB27C);

  static const _gradStops = [0.0, 0.59, 1.0];
  static const _gradColors = [
    Color(0xFF56BD12),
    Color(0xFF97D724),
    Color(0xFFEBF83C),
  ];

  static const double _roadBaseScale = 1.19;
  static const double _roadShiftX = 4.0;
  static const double _roadShiftY = 80.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        final baseScale = math.min(w / 390.0, h / 844.0);
        final k = baseScale.clamp(0.7, 1.1) as double;

        final panelRadius = (24.0 * k).clamp(18.0, 26.0) as double;
        final boltSize = (18.0 * k).clamp(14.0, 22.0) as double;

        final titleSize = (64.0 * k).clamp(40.0, 72.0) as double;

        final outerHPad = (24.0 * k).clamp(16.0, 32.0) as double;
        final outerTPad = (28.0 * k).clamp(16.0, 34.0) as double;
        final outerBPad = (20.0 * k).clamp(12.0, 24.0) as double;

        final cardHeightFromWidth =
            (w * 0.65).clamp(230.0, 420.0) as double;
        final cardHeightFromHeight =
            (h * 0.55).clamp(230.0, 420.0) as double;
        final cardHeight =
            math.min(cardHeightFromWidth, cardHeightFromHeight);

        final cardRadius = (28.0 * k).clamp(20.0, 30.0) as double;

        final innerHPad = (24.0 * k).clamp(16.0, 28.0) as double;
        final innerTPad = (24.0 * k).clamp(14.0, 28.0) as double;
        final innerBPad = (20.0 * k).clamp(12.0, 24.0) as double;

        final fieldRadius = (18.0 * k).clamp(12.0, 20.0) as double;
        final fieldVPad = (12.0 * k).clamp(10.0, 14.0) as double;
        final fieldFont = (18.0 * k).clamp(14.0, 20.0) as double;
        final buttonFont = (16.0 * k).clamp(14.0, 18.0) as double;

        final roadScale = _roadBaseScale * (0.9 + 0.1 * k);
        final roadShiftX = _roadShiftX * k;
        final roadShiftY = _roadShiftY * k;

        return Container(
          decoration: BoxDecoration(
            color: _panelColor,
            borderRadius: BorderRadius.circular(panelRadius),
            boxShadow: const [
              BoxShadow(
                color: Color(0x6636FF00),
                blurRadius: 36,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(top: 12, left: 12, child: _Bolt(size: boltSize)),
              Positioned(top: 12, right: 12, child: _Bolt(size: boltSize)),
              Positioned(bottom: 12, left: 12, child: _Bolt(size: boltSize)),
              Positioned(bottom: 12, right: 12, child: _Bolt(size: boltSize)),
              SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  outerHPad,
                  outerTPad,
                  outerHPad,
                  outerBPad,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Подтверждение',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: _titleLime,
                        shadows: const [
                          Shadow(
                            color: Color(0x40000000),
                            offset: Offset(0, 2),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: (12.0 * k).clamp(8.0, 16.0) as double,
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(cardRadius),
                      child: Container(
                        height: cardHeight,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment(-0.95, -0.95),
                            end: Alignment(0.95, 0.95),
                            colors: _gradColors,
                            stops: _gradStops,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 12,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: 0.66,
                                  child: Transform.translate(
                                    offset: Offset(roadShiftX, roadShiftY),
                                    child: Transform.scale(
                                      scale: roadScale,
                                      alignment: Alignment.bottomCenter,
                                      child: Image.asset(
                                        'assets/images/login_art.png',
                                        alignment: Alignment.bottomCenter,
                                        color: const Color(0x33000000),
                                        fit: BoxFit.cover,
                                        filterQuality: FilterQuality.high,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                innerHPad,
                                innerTPad,
                                innerHPad,
                                innerBPad,
                              ),
                              child: _ConfirmForm(
                                fieldRadius: fieldRadius,
                                fieldVPad: fieldVPad,
                                fieldFont: fieldFont,
                                buttonFont: buttonFont,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: (10.0 * k).clamp(8.0, 14.0) as double,
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          'Вернуться',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ConfirmForm extends StatefulWidget {
  const _ConfirmForm({
    required this.fieldRadius,
    required this.fieldVPad,
    required this.fieldFont,
    required this.buttonFont,
  });

  final double fieldRadius;
  final double fieldVPad;
  final double fieldFont;
  final double buttonFont;

  @override
  State<_ConfirmForm> createState() => _ConfirmFormState();
}

class _ConfirmFormState extends State<_ConfirmForm> {
  final _codeController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _codeController.text.trim();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите код')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // DEBUG: у сырого бэка подтверждения кода нет.
      // Просто пропускаем дальше. Позже подключим реальный эндпоинт, если он появится.
      await Future<void>.delayed(const Duration(milliseconds: 200));

      if (!mounted) return;
      Navigator.of(context)
          .pushNamedAndRemoveUntil('/home', (route) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось подтвердить: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: 'Код из письма',
            hintStyle: const TextStyle(color: _ConfirmPanel._inputText),
            isDense: true,
            filled: true,
            fillColor: _ConfirmPanel._inputFill,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: widget.fieldVPad,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.fieldRadius),
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.fieldRadius),
              borderSide: const BorderSide(
                color: Color(0xFF1F1F22),
                width: 1.2,
              ),
            ),
          ),
          style: TextStyle(
            color: _ConfirmPanel._inputText,
            fontSize: widget.fieldFont,
            fontWeight: FontWeight.w700,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _loading ? null : _submit,
          style: ElevatedButton.styleFrom(
            elevation: 3,
            backgroundColor: _ConfirmPanel._inputFill,
            foregroundColor: _ConfirmPanel._inputText,
            padding: EdgeInsets.symmetric(
              vertical: widget.fieldVPad,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.fieldRadius),
            ),
          ),
          child: _loading
              ? SizedBox(
                  width: widget.buttonFont,
                  height: widget.buttonFont,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  'Подтвердить',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: widget.buttonFont,
                  ),
                ),
        ),
      ],
    );
  }
}

class _Bolt extends StatelessWidget {
  const _Bolt({this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/bolt.png',
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
