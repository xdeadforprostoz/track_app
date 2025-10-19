import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              // такие же адаптивные ограничения, как на экране логина
              constraints: BoxConstraints(
                maxWidth: (size.width * 0.92).clamp(360.0, 620.0),
                maxHeight: size.height * 0.92,
              ),
              child: const _RegisterPanel(),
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
  static const _titleLime  = Color(0xFFB7FF32);
  static const _inputFill  = Color(0xFFB7DDA6);
  static const _inputText  = Color(0xFF8DB27C);

  static const _gradStops  = [0.0, 0.59, 1.0];
  static const _gradColors = [
    Color(0xFF56BD12),
    Color(0xFF97D724),
    Color(0xFFEBF83C),
  ];

  // ==== РУЧКИ ДЛЯ ПОДГОНКИ =========================================
  // 1) Заголовок
  static const double? titleSizeOverride = null; // если не null — будет использован этот размер
  static const double  titleScale        = 1.00; // масштаб заголовка
  static const double  leftWordShiftX    = 1.5;  // «Регистра» сдвиг по X
  static const double  leftWordShiftY    = 0.0;  // «Регистра» сдвиг по Y
  static const double  rightWordShiftX   = -1.5;  // «ция» сдвиг по X
  static const double  rightWordShiftY   = 0.0;  // «ция» сдвиг по Y
  static const double  gapBeforeIcon     = 0.0;  // зазор между «Регистра» и иконкой
  static const double  gapAfterIcon      = 0.0;  // зазор между иконкой и «ция»

  // 2) Иконка-трасса в заголовке
  static const double logoScale        = 1.10;
  static const double logoShiftX       = 0.0;
  static const double logoShiftY       = -3.0;
  static const double logoBaselineAdd  = 0.0;

  // 3) Фон-«дорога» в карточке
  static const double roadScale        = 1.08;
  static const double roadShiftX       = 4.0;
  static const double roadShiftY       = 80.0;
  // =================================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        final kW = (w / 600).clamp(0.72, 1.0).toDouble();
        final kH = (h / 900).clamp(0.82, 1.0).toDouble();
        final k  = (kW * 0.75 + kH * 0.25);

        final panelRadius = (24.0 * k).clamp(20.0, 26.0);
        final boltSize    = (18.0 * k).clamp(16.0, 22.0);

        // База размера заголовка (как на логине), с возможностью переопределения/масштаба
        final baseTitle   = (56.0 * (w / 340).clamp(0.86, 1.04)).clamp(40.0, 68.0);
        final titleSize   = (titleSizeOverride ?? baseTitle) * titleScale;
        final gSize       = titleSize * 0.54;
        final gBaseline   = titleSize * 0.82;

        final outerHPad   = (w * 0.045).clamp(18.0, 28.0);
        final outerTPad   = (w * 0.052).clamp(20.0, 34.0);
        final outerBPad   = (w * 0.040).clamp(12.0, 24.0);

        final cardHeight  = (w * 0.80).clamp(360.0, 560.0);
        final cardRadius  = (28.0 * k).clamp(22.0, 30.0);

        final innerHPad   = (w * 0.06).clamp(18.0, 34.0);
        final innerTPad   = (w * 0.05).clamp(16.0, 28.0);
        final innerBPad   = (w * 0.04).clamp(14.0, 24.0);

        final fieldRadius = (18.0 * k).clamp(14.0, 20.0);
        final fieldVPad   = (12.0 * k).clamp(10.0, 14.0);
        final fieldFont   = (15.0 * k).clamp(14.0, 16.0);
        final buttonFont  = (16.0 * k).clamp(15.0, 18.0);

        return Container(
          decoration: BoxDecoration(
            color: _panelColor,
            borderRadius: BorderRadius.circular(panelRadius),
            boxShadow: const [
              BoxShadow(color: Color.fromARGB(102, 255, 0, 0), blurRadius: 36, spreadRadius: 2),
              BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 8)),
            ],
          ),
          child: Stack(
            children: [
              Positioned(top: 12, left: 12,   child: _Bolt(size: boltSize)),
              Positioned(top: 12, right: 12,  child: _Bolt(size: boltSize)),
              Positioned(bottom: 12, left: 12,  child: _Bolt(size: boltSize)),
              Positioned(bottom: 12, right: 12, child: _Bolt(size: boltSize)),

              SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(outerHPad, outerTPad, outerHPad, outerBPad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ===== Заголовок по центру с ручками =====
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Transform.translate(
                            offset: const Offset(leftWordShiftX, leftWordShiftY),
                            child: _Title(text: 'Регистр', size: 40),
                          ),
                          SizedBox(width: gapBeforeIcon),
                          Transform.translate(
                            offset: const Offset(logoShiftX, logoShiftY),
                            child: Baseline(
                              baseline: gBaseline + logoBaselineAdd,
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
                          SizedBox(width: gapAfterIcon),
                          Transform.translate(
                            offset: const Offset(rightWordShiftX, rightWordShiftY),
                            child: _Title(text: 'ция', size: 40),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: (12.0 * k).clamp(8.0, 16.0)),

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
                            BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 5)),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // фон-«дорога» с ручками
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: 0.66,
                                  child: Transform.translate(
                                    offset: const Offset(roadShiftX, roadShiftY),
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
                            Padding(
                              padding: EdgeInsets.fromLTRB(innerHPad, innerTPad, innerHPad, innerBPad),
                              child: _RegisterForm(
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

                    SizedBox(height: (10.0 * k).clamp(8.0, 14.0)),

                    GestureDetector(
                      onTap: () => Navigator.of(context).pushReplacementNamed('/login'),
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
    required this.buttonFont,
  });

  final double fieldRadius;
  final double fieldVPad;
  final double fieldFont;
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

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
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
        ),
        const SizedBox(height: 12),
        _Field(
          hint: 'Подтвердите свой пароль',
          controller: _confirm,
          isPassword: true,
          obscure: _obscureConfirm,                       // <-- латинские буквы
          onToggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm),
          prefix: Icons.lock_outline,
          radius: widget.fieldRadius,
          vPad: widget.fieldVPad,
          fontSize: widget.fieldFont,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Spacer(),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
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
              child: Text(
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
      textHeightBehavior: const TextHeightBehavior(applyHeightToFirstAscent: false),
      style: TextStyle(
        fontSize: size,
        height: 1.0,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.5,
        color: _RegisterPanel._titleLime,
        shadows: const [
          Shadow(color: Color(0x40000000), offset: Offset(0, 2), blurRadius: 6),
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
        hintStyle: const TextStyle(color: _RegisterPanel._inputText),
        isDense: true,
        filled: true,
        fillColor: _RegisterPanel._inputFill,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: vPad),
        prefixIcon: prefix != null
            ? Icon(prefix, size: 20, color: _RegisterPanel._inputText)
            : null,
        suffixIcon: isPassword
            ? IconButton(
                splashRadius: 18,
                icon: Icon(
                  obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                  color: _RegisterPanel._inputText,
                ),
                onPressed: onToggleObscure,
              )
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: Colors.transparent, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: Color(0xFF1F1F22), width: 1.2),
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
      child: Image.asset('assets/images/bolt.png', filterQuality: FilterQuality.high),
    );
  }
}
