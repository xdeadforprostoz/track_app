import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/app_background.dart';

/// Локальный замок ориентации: пока экран в дереве — строго портрет.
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
    // оставляем портрет как дефолт при выходе
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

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
                // те же рамки, что и на логине
                constraints: BoxConstraints(
                  maxWidth: (size.width * 0.92).clamp(300.0, 620.0),
                  maxHeight: size.height * 0.92,
                ),
                child: const _RegisterPanel(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterPanel extends StatelessWidget {
  const _RegisterPanel();

  // ===== цвета как в макете =====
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

  // ==== РУЧКИ ДЛЯ ПОДГОНКИ =========================================
  // Заголовок
  static const double? titleSizeOverride = null; // если не null — используем это значение
  static const double titleScale = 0.90; // глобальный множитель

  // Сдвиги частей текста "Регистр" / "ция"
  static const double leftWordShiftX = 1.5;
  static const double leftWordShiftY = 0.0;
  static const double rightWordShiftX = -1.5;
  static const double rightWordShiftY = 0.0;

  // Зазоры до/после иконки-дороги
  static const double gapBeforeIcon = 0.0;
  static const double gapAfterIcon = 0.0;

  // Иконка-трасса в заголовке
  static const double logoScale = 1.30;
  static const double logoShiftX = 0.0;
  static const double logoShiftY = 7.0;
  static const double logoBaselineAdd = 0.0;

  // Фон-«дорога» в карточке
  static const double bgRoadScaleBase = 1.08;
  static const double bgRoadShiftX = 4.0;
  static const double bgRoadShiftY = 80.0;

  // ——— Размеры текста/иконок в полях ———
  static const double? inputTextSizeOverride = 14;
  static const double? hintTextSizeOverride = null;
  static const double? inputIconSizeOverride = 16;
  // =================================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        // базовый референс как на логине: 390x844
        final baseScale = math.min(w / 390.0, h / 844.0);
        final k = baseScale.clamp(0.7, 1.1) as double;

        // Радиусы и болты панели
        final panelRadius = (24.0 * k).clamp(18.0, 26.0) as double;
        final boltSize = (18.0 * k).clamp(14.0, 22.0) as double;

        // Заголовок "Регистр [иконка] ция"
        final titleSizeBase = (80.0 * k).clamp(40.0, 90.0) as double;
        final titleSize = ((titleSizeOverride ?? titleSizeBase) * titleScale);

        // Иконка-дорога в заголовке
        final gSize = titleSize * 0.54;
        final gBaseline = titleSize * 0.82;

        // масштабируем сдвиги частей заголовка
        final leftShiftX = leftWordShiftX * k;
        final leftShiftY = leftWordShiftY * k;
        final rightShiftX = rightWordShiftX * k;
        final rightShiftY = rightWordShiftY * k;

        final logoShiftXScaled = logoShiftX * k;
        final logoShiftYScaled = logoShiftY * k;
        final logoBaselineAddScaled = logoBaselineAdd * k;

        final gapBeforeIconScaled = gapBeforeIcon * k;
        final gapAfterIconScaled = gapAfterIcon * k;

        // Внешние отступы по краям чёрной панели
        final outerHPad = (24.0 * k).clamp(16.0, 32.0) as double;
        final outerTPad = (28.0 * k).clamp(16.0, 34.0) as double;
        final outerBPad = (20.0 * k).clamp(12.0, 24.0) as double;

        // Карточка с формой регистрации
        final cardHeightFromWidth = (w * 0.90).clamp(360.0, 640.0) as double;
        final cardHeightFromHeight = (h * 0.60).clamp(360.0, 640.0) as double;
        final cardHeight = math.min(cardHeightFromWidth, cardHeightFromHeight);

        final cardRadius = (28.0 * k).clamp(20.0, 30.0) as double;

        // Внутренние отступы формы внутри карточки
        final innerHPad = (24.0 * k).clamp(16.0, 28.0) as double;
        final innerTPad = (24.0 * k).clamp(14.0, 28.0) as double;
        final innerBPad = (20.0 * k).clamp(12.0, 24.0) as double;

        // Поля ввода
        final autoFieldFont = (15.0 * k).clamp(13.0, 16.0) as double;
        final fieldFont = (inputTextSizeOverride ?? autoFieldFont).toDouble();

        final hintFont = (hintTextSizeOverride ?? (fieldFont * 0.92)).toDouble();

        final iconSize = (inputIconSizeOverride ?? (fieldFont * 1.1))
            .clamp(16.0, 28.0)
            .toDouble();

        final fieldRadius = (18.0 * k).clamp(12.0, 20.0) as double;
        final fieldVPad = (fieldFont * 0.8).clamp(10.0, 18.0) as double;

        final buttonFont = (16.0 * k).clamp(14.0, 18.0) as double;

        // Параметры фоновой "дороги" внутри карточки
        final bgScale = bgRoadScaleBase * (0.9 + 0.1 * k);
        final bgShiftX = bgRoadShiftX * k;
        final bgShiftY = bgRoadShiftY * k;

        return Container(
          decoration: BoxDecoration(
            color: _panelColor,
            borderRadius: BorderRadius.circular(panelRadius),
            boxShadow: const [
              // красноватое свечение
              BoxShadow(
                color: Color(0x66FF0000),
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

              // контент со скроллом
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
                    // ===== Заголовок =====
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
                            Transform.translate(
                              offset: Offset(leftShiftX, leftShiftY),
                              child: _Title(text: 'Регистр', size: titleSize),
                            ),
                            SizedBox(width: gapBeforeIconScaled),
                            Transform.translate(
                              offset: Offset(logoShiftXScaled, logoShiftYScaled),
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
                            SizedBox(width: gapAfterIconScaled),
                            Transform.translate(
                              offset: Offset(rightShiftX, rightShiftY),
                              child: _Title(text: 'ция', size: titleSize),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(
                      height: (12.0 * k).clamp(8.0, 16.0).toDouble(),
                    ),

                    // ===== Карточка с формой =====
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
                            // фон-«дорога»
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
                                        color: Color(0x33000000),
                                        fit: BoxFit.cover,
                                        filterQuality: FilterQuality.high,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // форма регистрации
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                innerHPad,
                                innerTPad,
                                innerHPad,
                                innerBPad,
                              ),
                              child: _RegisterForm(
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

                    // ===== Ссылка "Уже есть аккаунт? Войти" =====
                    GestureDetector(
                      onTap: () =>
                          Navigator.of(context).pushReplacementNamed('/login'),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          'Уже есть аккаунт? Войти',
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

// ================= ФОРМА =================

class _RegisterForm extends StatefulWidget {
  const _RegisterForm({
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
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscurePwd = true;
  bool _obscureConfirm = true;
  bool _loading = false;

  // База твоего сервера
  static const _baseUrl = 'http://carserver.bitwave.studio';

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt', token);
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

  /// Регистрация: пытаемся разными именами полей, чтобы не упереться в несовпадение контрактов.
  Future<void> _registerOnBackend({
    required String loginValue,
    required String name,
    required String password,
  }) async {
    final dio = _dio();

    final variants = <Map<String, dynamic>>[
      {'username': loginValue, 'password': password, 'name': name},
      {'login': loginValue, 'password': password, 'name': name},
      {'email': loginValue, 'password': password, 'name': name},
      // иногда регистрируют без name
      {'username': loginValue, 'password': password},
      {'login': loginValue, 'password': password},
      {'email': loginValue, 'password': password},
    ];

    DioException? lastErr;

    for (final data in variants) {
      try {
        await dio.post('/users/register', data: data);
        return;
      } on DioException catch (e) {
        lastErr = e;
        // если "уже существует" / 409 — дальше пробовать варианты смысла нет
        final sc = e.response?.statusCode;
        if (sc == 409) rethrow;
        // если 400 — может быть из-за ключа, пробуем следующий вариант
      }
    }

    throw lastErr ??
        DioException(
          requestOptions: RequestOptions(path: '$_baseUrl/users/register'),
          message: 'Register failed',
          type: DioExceptionType.unknown,
        );
  }

  /// Логин сразу после регистрации
  Future<String> _loginGetToken({
    required String loginValue,
    required String password,
  }) async {
    final dio = _dio();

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

  Future<void> _handleRegister() async {
    final email = _email.text.trim();
    final name = _name.text.trim();
    final password = _password.text.trim();
    final confirm = _confirm.text.trim();

    if (email.isEmpty || name.isEmpty || password.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль должен быть не менее 6 символов')),
      );
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароли не совпадают')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      // ВАЖНО: UI оставляем "почта", но на бэкенд это уходит как login/username/email (с вариантами)
      final loginValue = email;

      await _registerOnBackend(
        loginValue: loginValue,
        name: name,
        password: password,
      );

      final token = await _loginGetToken(
        loginValue: loginValue,
        password: password,
      );

      await _saveToken(token);

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/home');
    } on DioException catch (e) {
      if (!mounted) return;

      final sc = e.response?.statusCode;
      String message = 'Не удалось зарегистрироваться';

      if (sc == 409) {
        message = 'Пользователь уже существует';
      } else if (sc == 400) {
        message = 'Некорректные данные регистрации';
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
        SnackBar(content: Text('Не удалось зарегистрироваться: $e')),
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
        const SizedBox(height: 12),
        _Field(
          hint: 'Введите ваше Имя',
          controller: _name,
          keyboardType: TextInputType.name,
          prefix: Icons.person_outline,
          radius: widget.fieldRadius,
          vPad: widget.fieldVPad,
          fontSize: widget.fieldFont,
          hintFontSize: widget.hintFont,
          iconSize: widget.iconSize,
        ),
        const SizedBox(height: 12),
        _Field(
          hint: 'Введите свой пароль',
          controller: _password,
          isPassword: true,
          obscure: _obscurePwd,
          onToggleObscure: () => setState(() => _obscurePwd = !_obscurePwd),
          prefix: Icons.lock_outline,
          radius: widget.fieldRadius,
          vPad: widget.fieldVPad,
          fontSize: widget.fieldFont,
          hintFontSize: widget.hintFont,
          iconSize: widget.iconSize,
        ),
        const SizedBox(height: 12),
        _Field(
          hint: 'Подтвердите свой пароль',
          controller: _confirm,
          isPassword: true,
          obscure: _obscureConfirm,
          onToggleObscure: () =>
              setState(() => _obscureConfirm = !_obscureConfirm),
          prefix: Icons.lock_outline,
          radius: widget.fieldRadius,
          vPad: widget.fieldVPad,
          fontSize: widget.fieldFont,
          hintFontSize: widget.hintFont,
          iconSize: widget.iconSize,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Spacer(),
            ElevatedButton(
              onPressed: _loading ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                elevation: 3,
                backgroundColor: _RegisterPanel._inputFill,
                foregroundColor: _RegisterPanel._inputText,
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
                      'Регистрация',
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

// ================ Утилиты/виджеты ================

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
        color: _RegisterPanel._titleLime,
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
    this.isPassword = false,
    this.obscure = true,
    this.onToggleObscure,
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

  final bool isPassword;
  final bool obscure;
  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword ? obscure : false,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: _RegisterPanel._inputText,
          fontSize: hintFontSize,
          fontWeight: FontWeight.w500,
        ),
        isDense: true,
        filled: true,
        fillColor: _RegisterPanel._inputFill,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: vPad,
        ),
        prefixIcon: prefix != null
            ? Icon(
                prefix,
                size: iconSize,
                color: _RegisterPanel._inputText,
              )
            : null,
        suffixIcon: isPassword
            ? IconButton(
                splashRadius:
                    (iconSize * 0.9).clamp(14.0, 24.0).toDouble(),
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: iconSize,
                  color: _RegisterPanel._inputText,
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
        color: _RegisterPanel._inputText,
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
