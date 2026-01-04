import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

import '../../widgets/app_background.dart';

/// Публичный экран смены пароля
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return _PortraitLock(
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.transparent,
        body: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: AppBackground(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (size.width * 0.92).clamp(300.0, 620.0),
                    maxHeight: size.height * 0.92,
                  ),
                  child: const _RestorePanel(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Локальная обёртка: пока виджет в дереве — разрешён только portraitUp.
class _PortraitLock extends StatefulWidget {
  final Widget child;
  const _PortraitLock({required this.child});

  @override
  State<_PortraitLock> createState() => _PortraitLockState();
}

class _PortraitLockState extends State<_PortraitLock>
    with WidgetsBindingObserver {
  Future<void> _apply() =>
      SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _apply(); // фиксируем сразу
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _apply(); // переустановить после возврата из бэкграунда
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // оставляем портрет (жёстко)
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ─────────────────────────────────────────────────────────────
// ДАЛЬШЕ — твой _RestorePanel, _RestoreForm, _Title, _Field, _Bolt
// Дизайн не трогаем
// ─────────────────────────────────────────────────────────────

class _RestorePanel extends StatelessWidget {
  const _RestorePanel();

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

  static const _blueGlow = Color(0x663B6CFF);

  static const double logoScale = 2.20;
  static const double logoShiftX = 0.0;
  static const double logoShiftY = 5.0;
  static const double logoBaselineAdd = 0.0;

  static const double wordGapNudge = 5.0;

  static const double roadBaseScale = 1.09;
  static const double roadShiftX = 4.0;
  static const double roadShiftY = 80.0;

  static const double? inputTextSizeOverride = null;
  static const double? hintTextSizeOverride = null;
  static const double? inputIconSizeOverride = null;

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.of(context).viewInsets.bottom;

    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        final baseScale = math.min(w / 390.0, h / 844.0);
        final k = baseScale.clamp(0.7, 1.1) as double;

        final panelRadius = (24.0 * k).clamp(18.0, 26.0) as double;
        final boltSize = (18.0 * k).clamp(14.0, 22.0) as double;

        final titleSizeBase = (88.0 * k).clamp(56.0, 100.0) as double;
        final titleSize = titleSizeBase;

        final gSize = titleSize * 0.34;
        final gBaseline = titleSize * 0.78;

        final logoShiftXScaled = logoShiftX * k;
        final logoShiftYScaled = logoShiftY * k;
        final logoBaselineAddScaled = logoBaselineAdd * k;
        final wordGapNudgeScaled = wordGapNudge * k;

        final outerHPad = (24.0 * k).clamp(16.0, 32.0) as double;
        final outerTPad = (28.0 * k).clamp(16.0, 34.0) as double;
        final outerBPad = (20.0 * k).clamp(12.0, 24.0) as double;

        final cardHeightFromWidth =
            (w * 0.80).clamp(320.0, 560.0) as double;
        final cardHeightFromHeight =
            (h * 0.55).clamp(320.0, 560.0) as double;
        final cardHeight = math.min(cardHeightFromWidth, cardHeightFromHeight);

        final cardRadius = (28.0 * k).clamp(20.0, 30.0) as double;

        final innerHPad = (24.0 * k).clamp(16.0, 28.0) as double;
        final innerTPad = (24.0 * k).clamp(14.0, 28.0) as double;
        final innerBPad = (20.0 * k).clamp(12.0, 24.0) as double;

        final autoFieldFont = (15.0 * k).clamp(13.0, 16.0) as double;
        final fieldFont = (inputTextSizeOverride ?? autoFieldFont).toDouble();
        final hintFont =
            (hintTextSizeOverride ?? (fieldFont * 0.92)).toDouble();
        final iconSize = (inputIconSizeOverride ?? (fieldFont * 1.1))
            .clamp(16.0, 28.0)
            .toDouble();

        final fieldRadius = (18.0 * k).clamp(12.0, 20.0) as double;
        final fieldVPad = (fieldFont * 0.8).clamp(10.0, 18.0) as double;

        final buttonFont = (16.0 * k).clamp(14.0, 18.0) as double;

        final bgScale = roadBaseScale * (0.9 + 0.1 * k);
        final bgShiftX = roadShiftX * k;
        final bgShiftY = roadShiftY * k;

        return Container(
          decoration: BoxDecoration(
            color: _panelColor,
            borderRadius: BorderRadius.circular(panelRadius),
            boxShadow: const [
              BoxShadow(
                color: _blueGlow,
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
                  outerBPad + (kb > 0 ? kb * 0.6 : 0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Заголовок
                    SizedBox(
                      width: double.infinity,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            _Title(text: 'Восст', size: titleSize),
                            Transform.translate(
                              offset: Offset(
                                logoShiftXScaled,
                                logoShiftYScaled,
                              ),
                              child: Baseline(
                                baseline: gBaseline + logoBaselineAddScaled,
                                baselineType: TextBaseline.alphabetic,
                                child: Transform.scale(
                                  scale: logoScale,
                                  child: Image.asset(
                                    'assets/images/title_highway.png',
                                    width: gSize,
                                    height: gSize,
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: Offset(wordGapNudgeScaled, 0),
                              child: _Title(text: 'новление', size: titleSize),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(
                      height: (12.0 * k).clamp(8.0, 16.0).toDouble(),
                    ),

                    // Зелёная карточка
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
                                    offset: Offset(bgShiftX, bgShiftY),
                                    child: Transform.scale(
                                      scale: bgScale,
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
                              child: _RestoreForm(
                                fieldRadius: fieldRadius,
                                fieldVPad: fieldVPad,
                                fieldFont: fieldFont,
                                hintFont: hintFont,
                                iconSize: iconSize,
                                buttonFont: buttonFont,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(
                      height: (10.0 * k).clamp(8.0, 14.0).toDouble(),
                    ),

                    GestureDetector(
                      onTap: () {
                        final nav = Navigator.of(context);
                        if (nav.canPop()) {
                          nav.pop();
                        } else {
                          nav.pushReplacementNamed('/login');
                        }
                      },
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

class _RestoreForm extends StatefulWidget {
  const _RestoreForm({
    required this.fieldRadius,
    required this.fieldVPad,
    required this.fieldFont,
    required this.hintFont,
    required this.iconSize,
    required this.buttonFont,
  });

  final double fieldRadius;
  final double fieldVPad;
  final double fieldFont;
  final double hintFont;
  final double iconSize;
  final double buttonFont;

  @override
  State<_RestoreForm> createState() => _RestoreFormState();
}

class _RestoreFormState extends State<_RestoreForm> {
  final _email = TextEditingController();
  bool _loading = false;

  // База твоего сервера
  static const _baseUrl = 'http://carserver.bitwave.studio';

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Dio _dio() => Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          headers: {'Content-Type': 'application/json'},
        ),
      );

  Future<void> _handleReset() async {
    final email = _email.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите почту')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final dio = _dio();

      // На сервере сейчас, скорее всего, нет восстановления пароля,
      // но мы делаем "best effort" на будущее:
      final variants = <String>[
        '/users/reset-password',
        '/auth/reset-password',
        '/users/password-reset',
        '/auth/password-reset',
      ];

      DioException? lastErr;

      for (final path in variants) {
        try {
          final res = await dio.post(path, data: {
            'email': email,
            'login': email,
            'username': email,
          });

          // если сервер ответил 200/204 — считаем что запрос принят
          final sc = res.statusCode ?? 200;
          if (sc >= 200 && sc < 300) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Запрос на смену пароля отправлен.\n'
                  'Если сервер настроен на письма — проверьте почту: $email',
                ),
              ),
            );
            Navigator.of(context).pop();
            return;
          }
        } on DioException catch (e) {
          lastErr = e;

          // если 404 — пробуем другой path
          if (e.response?.statusCode == 404) continue;

          // если нет соединения — сразу наружу
          if (e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout) {
            rethrow;
          }
        }
      }

      // Если все варианты дали 404 — значит в бэке нет этой функции
      final sc = lastErr?.response?.statusCode;
      if (!mounted) return;

      if (sc == 404) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Смена пароля пока не поддерживается на сервере.\n'
              'Попросите добавить эндпоинт восстановления пароля.',
            ),
          ),
        );
        return;
      }

      // Иначе покажем что вернул сервер
      String message = 'Не удалось отправить запрос';
      if (lastErr?.response?.data is Map) {
        final m = lastErr!.response!.data as Map;
        final serverMsg = (m['message'] ?? m['error'] ?? m['errors'])?.toString();
        if (serverMsg != null && serverMsg.isNotEmpty) message = serverMsg;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } on DioException catch (e) {
      if (!mounted) return;

      String message = 'Не удалось отправить запрос';
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        message = 'Нет соединения с сервером';
      } else if (e.response?.data is Map) {
        final m = e.response!.data as Map;
        final serverMsg = (m['message'] ?? m['error'] ?? m['errors'])?.toString();
        if (serverMsg != null && serverMsg.isNotEmpty) message = serverMsg;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось отправить запрос: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Field(
          hint: 'Введите свою почту',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          prefix: Icons.email_outlined,
          radius: widget.fieldRadius,
          vPad: widget.fieldVPad,
          fontSize: widget.fieldFont,
          hintFontSize: widget.hintFont,
          iconSize: widget.iconSize,
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.center,
          child: ElevatedButton(
            onPressed: _loading ? null : _handleReset,
            style: ElevatedButton.styleFrom(
              elevation: 3,
              backgroundColor: _RestorePanel._inputFill,
              foregroundColor: _RestorePanel._inputText,
              padding: EdgeInsets.symmetric(
                horizontal: 22,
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
                    'Сменить пароль',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: widget.buttonFont,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.text, required this.size});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: false,
      ),
      style: TextStyle(
        fontSize: size,
        height: 1.0,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.5,
        color: _RestorePanel._titleLime,
        shadows: const [
          Shadow(
            color: Color(0x40000000),
            offset: Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.hint,
    required this.controller,
    required this.radius,
    required this.vPad,
    required this.fontSize,
    required this.hintFontSize,
    required this.iconSize,
    this.keyboardType,
    this.prefix,
  });

  final String hint;
  final TextEditingController controller;
  final double radius;
  final double vPad;
  final double fontSize;
  final double hintFontSize;
  final double iconSize;

  final TextInputType? keyboardType;
  final IconData? prefix;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: _RestorePanel._inputText,
          fontSize: hintFontSize,
          fontWeight: FontWeight.w500,
        ),
        isDense: true,
        filled: true,
        fillColor: _RestorePanel._inputFill,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: vPad,
        ),
        prefixIcon: prefix != null
            ? Icon(
                prefix,
                size: iconSize,
                color: _RestorePanel._inputText,
              )
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(
            color: Colors.transparent,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(
            color: Color(0xFF1F1F22),
            width: 1.2,
          ),
        ),
      ),
      style: TextStyle(
        color: _RestorePanel._inputText,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
      ),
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
