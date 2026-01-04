import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/app_background.dart';

/// Локальный замок ориентации: пока виджет в дереве — строго портрет.
class _PortraitLock extends StatefulWidget {
  final Widget child;
  const _PortraitLock({required this.child});

  @override
  State<_PortraitLock> createState() => _PortraitLockState();
}

class _PortraitLockState extends State<_PortraitLock> with WidgetsBindingObserver {
  Future<void> _apply() =>
      SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _apply();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _apply();
  }

  @override
  void didUpdateWidget(covariant _PortraitLock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _apply();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _apply();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // оставляем портрет дефолтом
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return _PortraitLock(
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            top: false,
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  // было min 360 → ломало узкие экраны. теперь от 300.
                  maxWidth: (size.width * 0.92).clamp(300.0, 620.0),
                  maxHeight: size.height * 0.92,
                ),
                child: const _LoginPanel(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Панель логина с адаптивной геометрией
// ─────────────────────────────────────────────────────────────
class _LoginPanel extends StatelessWidget {
  const _LoginPanel();

  // Цвета / градиенты (фиксированные)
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

  // базовые оффсеты/сдвиги композиции заголовка из макета
  static const double _titleFirstShiftX = 25.0;
  static const double _logoScale = 1.15;
  static const double _logoShiftX = -11.0;
  static const double _logoShiftY = 30.0;
  static const double _logoBaselineAdd = 0.0;
  static const double _titleTighten = 20.0;

  // фоновые машинки / трек
  static const double _roadBaseScale = 1.19;
  static const double _roadShiftX = 4.0;
  static const double _roadShiftY = 80.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        // базовый референс: 390x844 (типичный телефон)
        final baseScale = math.min(w / 390.0, h / 844.0);
        final k = baseScale.clamp(0.7, 1.1) as double;

        // радиусы и болты по углам панели
        final panelRadius = (24.0 * k).clamp(18.0, 26.0) as double;
        final boltSize = (18.0 * k).clamp(14.0, 22.0) as double;

        // заголовок "В [лого] йти"
        final titleSize = (108.0 * k).clamp(56.0, 116.0) as double;
        final gSize = titleSize * 0.80;
        final gBaseline = titleSize * 0.70;

        // смещения заголовка/лого (масштабируемые)
        final titleFirstShiftX = (_titleFirstShiftX * k);
        final logoShiftX = (_logoShiftX * k);
        final logoShiftY = (_logoShiftY * k);
        final logoBaselineAdd = (_logoBaselineAdd * k); // сейчас 0
        final titleTighten = (_titleTighten * k);

        // внешние отступы внутри чёрной панели
        final outerHPad = (24.0 * k).clamp(16.0, 32.0) as double;
        final outerTPad = (28.0 * k).clamp(16.0, 34.0) as double;
        final outerBPad = (20.0 * k).clamp(12.0, 24.0) as double;

        // карточка с градиентом и формой
        final cardHeightFromWidth = (w * 0.75).clamp(260.0, 520.0) as double;
        final cardHeightFromHeight = (h * 0.55).clamp(260.0, 520.0) as double;
        final cardHeight = math.min(cardHeightFromWidth, cardHeightFromHeight);

        final cardRadius = (28.0 * k).clamp(20.0, 30.0) as double;

        // внутренние отступы формы внутри карточки
        final innerHPad = (24.0 * k).clamp(16.0, 28.0) as double;
        final innerTPad = (24.0 * k).clamp(14.0, 28.0) as double;
        final innerBPad = (20.0 * k).clamp(12.0, 24.0) as double;

        // инпуты
        final fieldRadius = (18.0 * k).clamp(12.0, 20.0) as double;
        final fieldVPad = (12.0 * k).clamp(10.0, 14.0) as double;
        final fieldFont = (15.0 * k).clamp(13.0, 16.0) as double;
        final buttonFont = (16.0 * k).clamp(14.0, 18.0) as double;

        // фон-арт (трасса)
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
              // болты по углам
              Positioned(top: 12, left: 12, child: _Bolt(size: boltSize)),
              Positioned(top: 12, right: 12, child: _Bolt(size: boltSize)),
              Positioned(bottom: 12, left: 12, child: _Bolt(size: boltSize)),
              Positioned(bottom: 12, right: 12, child: _Bolt(size: boltSize)),

              // контент со скроллом (если высоты экрана мало)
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
                    // ======== ЛОГО/ТАЙТЛ "В[иконка]йти" ========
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
                            Padding(
                              padding: EdgeInsets.only(left: titleFirstShiftX),
                              child: _Title(text: 'В', size: titleSize),
                            ),
                            Transform.translate(
                              offset: Offset(logoShiftX, logoShiftY),
                              child: Baseline(
                                baseline: gBaseline + logoBaselineAdd,
                                baselineType: TextBaseline.alphabetic,
                                child: Transform.scale(
                                  scale: _LoginPanel._logoScale,
                                  child: Image.asset(
                                    'assets/images/title_g.png',
                                    width: gSize,
                                    height: gSize,
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: Offset(-titleTighten, 0),
                              child: _Title(text: 'йти', size: titleSize),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: (12.0 * k).clamp(8.0, 16.0) as double),

                    // ======== ГРАДИЕНТНАЯ КАРТОЧКА С ФОРМОЙ ========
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
                            // подложка с треком / трассой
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
                                        color: Color(0x33000000),
                                        fit: BoxFit.cover,
                                        filterQuality: FilterQuality.high,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // форма логина
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                innerHPad,
                                innerTPad,
                                innerHPad,
                                innerBPad,
                              ),
                              child: _LoginForm(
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

                    SizedBox(height: (10.0 * k).clamp(8.0, 14.0) as double),

                    // ======== ССЫЛКА "Регистрация" ========
                    GestureDetector(
                      onTap: () => Navigator.of(context).pushNamed('/register'),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          'Нет аккаунта? Регистрация',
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

class _LoginForm extends StatefulWidget {
  const _LoginForm({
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
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  // ВАЖНО: дизайн/подписи не трогаем, поэтому оставил "email" как было.
  // Но на бэкенд отправляем это как "username/login".
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;
  bool _loading = false;

  // База твоего сервера
  static const _baseUrl = 'http://carserver.bitwave.studio';

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt', token);
  }

  /// Пытаемся залогиниться, сохранив JWT.
  /// На всякий случай поддерживаем разные имена поля (username/login/email),
  /// потому что в сыром бэке это часто плавает.
  Future<String> _requestToken({
    required String loginValue,
    required String password,
  }) async {
    final dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    final variants = <Map<String, dynamic>>[
      {'username': loginValue, 'password': password},
      {'login': loginValue, 'password': password},
      {'email': loginValue, 'password': password},
    ];

    DioException? lastErr;

    for (final data in variants) {
      try {
        final res = await dio.post('/auth/token', data: data);

        final body = res.data;
        if (body is Map && body['token'] is String) {
          return body['token'] as String;
        }

        // иногда токен может быть в другом ключе
        if (body is Map && body['access_token'] is String) {
          return body['access_token'] as String;
        }

        throw DioException(
          requestOptions: res.requestOptions,
          message: 'Token not found in response',
          response: res,
          type: DioExceptionType.badResponse,
        );
      } on DioException catch (e) {
        lastErr = e;
        // если 401/403 — дальше пробовать другие варианты смысла нет
        final sc = e.response?.statusCode;
        if (sc == 401 || sc == 403) rethrow;
      }
    }

    throw lastErr ??
        DioException(
          requestOptions: RequestOptions(path: '$_baseUrl/auth/token'),
          message: 'Login failed',
          type: DioExceptionType.unknown,
        );
  }

  Future<void> _handleLogin() async {
    final loginValue = _email.text.trim();
    final password = _password.text.trim();

    if (loginValue.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните почту и пароль')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      final token = await _requestToken(
        loginValue: loginValue,
        password: password,
      );

      await _saveToken(token);

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/home');
    } on DioException catch (e) {
      if (!mounted) return;

      final sc = e.response?.statusCode;

      String message = 'Не удалось войти';
      if (sc == 401 || sc == 403) {
        message = 'Неверный логин или пароль';
      } else if (sc == 400) {
        message = 'Некорректные данные для входа';
      } else if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        message = 'Нет соединения с сервером';
      } else if (e.response?.data is Map) {
        final m = e.response!.data as Map;
        final serverMsg = (m['message'] ?? m['error'] ?? m['errors'])?.toString();
        if (serverMsg != null && serverMsg.isNotEmpty) {
          message = serverMsg;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось войти: $e')),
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
          radius: widget.fieldRadius,
          vPad: widget.fieldVPad,
          fontSize: widget.fieldFont,
        ),
        const SizedBox(height: 12),
        _Field(
          hint: 'Введите свой пароль',
          controller: _password,
          isPassword: true,
          obscure: _obscure,
          onToggleObscure: () => setState(() => _obscure = !_obscure),
          radius: widget.fieldRadius,
          vPad: widget.fieldVPad,
          fontSize: widget.fieldFont,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pushNamed('/change_password'),
              child: const Text(
                'Забыли пароль?',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _loading ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                elevation: 3,
                backgroundColor: _LoginPanel._inputFill,
                foregroundColor: _LoginPanel._inputText,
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
                      'Войти',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: widget.buttonFont,
                      ),
                    ),
            ),
          ],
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
        color: _LoginPanel._titleLime,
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
    this.isPassword = false,
    this.obscure = true,
    this.onToggleObscure,
  });

  final String hint;
  final TextEditingController controller;
  final double radius;
  final double vPad;
  final double fontSize;

  final bool isPassword;
  final bool obscure;
  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? obscure : false,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _LoginPanel._inputText),
        isDense: true,
        filled: true,
        fillColor: _LoginPanel._inputFill,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: vPad,
        ),
        suffixIcon: isPassword
            ? IconButton(
                splashRadius: 18,
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: _LoginPanel._inputText,
                ),
                onPressed: onToggleObscure,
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
        color: _LoginPanel._inputText,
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
