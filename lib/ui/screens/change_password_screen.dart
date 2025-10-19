import 'package:flutter/material.dart';
import '../widgets/app_background.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // убираем системные паддинги сверху/снизу (immersive),
    // чтобы фон шёл edge-to-edge и ничего не «скакало»
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false, // клавиатуру обрабатываем внутри
      backgroundColor: Colors.transparent,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: AppBackground(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => FocusScope.of(context).unfocus(), // тап по фону закрывает клаву
            child: Center(
              child: ConstrainedBox(
                // те же адаптивные рамки, что и на логин/регистрации
                constraints: BoxConstraints(
                  maxWidth: (size.width * 0.92).clamp(360.0, 620.0),
                  maxHeight: size.height * 0.92,
                ),
                child: const _RestorePanel(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestorePanel extends StatelessWidget {
  const _RestorePanel();

  // ===== точные цвета из макета =====
  static const _panelColor = Color(0xFF101314); // тёмная панель
  static const _titleLime  = Color(0xFFB7FF32);

  static const _inputFill  = Color(0xFFB7DDA6);
  static const _inputText  = Color(0xFF8DB27C);

  static const _gradStops  = [0.0, 0.59, 1.0];
  static const _gradColors = [
    Color(0xFF56BD12), // 0%
    Color(0xFF97D724), // 59%
    Color(0xFFEBF83C), // 100%
  ];

  // Синяя подсветка (как на фигме)
  static const _blueGlow   = Color(0x663B6CFF);

  // ==== РУЧКИ ДЛЯ ПОДГОНКИ =========================================
  // Иконка-трасса в заголовке «Восст [иконка] новление»
  static const double logoScale       = 2.20; // масштаб PNG
  static const double logoShiftX      = 0.0;  // сдвиг X (px; + вправо)
  static const double logoShiftY      = 5.0;  // сдвиг Y (px; + вниз)
  static const double logoBaselineAdd = 0.0;  // добавить к baseline (px)
  // Доп. ручка: подтянуть правую часть слова ближе/дальше
  static const double wordGapNudge    = 5.0; // отриц. — ближе, положит. — дальше

  // «Дорога» внутри зелёной карточки
  static const double roadScale       = 1.09; // БОЛЬШЕ — фон крупнее (увеличен низ)
  static const double roadShiftX      = 4.0;  // сдвиг X
  static const double roadShiftY      = 80.0; // сдвиг Y вниз

  // ===== ГЛАВНОЕ: настраиваемые размеры текста в полях ============
  /// Явный размер текста в полях (если null — авто от экрана).
  static const double? inputTextSizeOverride = null; // напр. 18.0
  /// Явный размер hint-текста (если null — берётся от inputTextSize).
  static const double? hintTextSizeOverride  = null; // напр. 16.0
  /// Явный размер иконок (если null — берётся от inputTextSize).
  static const double? inputIconSizeOverride = null; // напр. 22.0
  // =================================================================

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.of(context).viewInsets.bottom; // высота клавиатуры

    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        // мягкие коэффициенты адаптации
        final kW = (w / 600).clamp(0.72, 1.0).toDouble();
        final kH = (h / 900).clamp(0.82, 1.0).toDouble();
        final k  = (kW * 0.75 + kH * 0.25);

        final panelRadius = (24.0 * k).clamp(20.0, 26.0);
        final boltSize    = (18.0 * k).clamp(16.0, 22.0);

        // заголовок (чуть меньше, чем «Войти», т.к. слово длиннее)
        final titleSize   = (88.0 * k).clamp(56.0, 100.0);
        final gSize       = titleSize * 0.34;           // размер иконки-трассы
        final gBaseline   = titleSize * 0.78;           // опорная линия

        // внешние отступы
        final outerHPad   = (w * 0.045).clamp(18.0, 28.0);
        final outerTPad   = (w * 0.052).clamp(20.0, 34.0);
        final outerBPad   = (w * 0.040).clamp(12.0, 24.0);

        // карточка
        final cardHeight  = (w * 0.80).clamp(360.0, 560.0);
        final cardRadius  = (28.0 * k).clamp(22.0, 30.0);

        // внутренние отступы формы
        final innerHPad   = (w * 0.06).clamp(18.0, 34.0);
        final innerTPad   = (w * 0.05).clamp(16.0, 28.0);
        final innerBPad   = (w * 0.04).clamp(14.0, 24.0);

        // ===== размеры текста в полях (с учётом ручек) =====
        final autoFieldFont = (15.0 * k).clamp(12.0, 22.0);
        final fieldFont     = (inputTextSizeOverride ?? autoFieldFont).toDouble();
        final hintFont      = (hintTextSizeOverride  ?? (fieldFont * 0.92)).toDouble();
        final iconSize      = (inputIconSizeOverride ?? (fieldFont * 1.1)).clamp(16.0, 28.0).toDouble();

        // паддинги под кегль
        final fieldRadius = (18.0 * k).clamp(14.0, 20.0);
        final fieldVPad   = (fieldFont * 0.8).clamp(10.0, 18.0);
        final buttonFont  = (16.0 * k).clamp(15.0, 18.0);

        return Container(
          decoration: BoxDecoration(
            color: _panelColor,
            borderRadius: BorderRadius.circular(panelRadius),
            boxShadow: const [
              BoxShadow(color: _blueGlow, blurRadius: 36, spreadRadius: 2),
              BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 8)),
            ],
          ),
          child: Stack(
            children: [
              // болты
              Positioned(top: 12, left: 12,   child: _Bolt(size: boltSize)),
              Positioned(top: 12, right: 12,  child: _Bolt(size: boltSize)),
              Positioned(bottom: 12, left: 12,  child: _Bolt(size: boltSize)),
              Positioned(bottom: 12, right: 12, child: _Bolt(size: boltSize)),

              // контент
              SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  outerHPad,
                  outerTPad,
                  outerHPad,
                  outerBPad + (kb > 0 ? kb * 0.6 : 0), // добавка под клавиатуру, без «скачка»
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ===== Заголовок по центру с иконкой-трассой =====
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          _Title(text: 'Восст', size: titleSize),

                          Transform.translate(
                            offset: Offset(logoShiftX, logoShiftY),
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

                          // лёгкая подстройка расстояния между частями
                          Transform.translate(
                            offset: const Offset(wordGapNudge, 0),
                            child: _Title(text: 'новление', size: titleSize),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: (12.0 * k).clamp(8.0, 16.0)),

                    // ===== Зелёная карточка =====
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
                            // фон-«дорога» (увеличен низ)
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

                            // форма
                            Padding(
                              padding: EdgeInsets.fromLTRB(innerHPad, innerTPad, innerHPad, innerBPad),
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

                    SizedBox(height: (10.0 * k).clamp(8.0, 14.0)),

                    // Вернуться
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

// ================= ФОРМА =================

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
  final _code  = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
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
          hintFontSize: widget.hintFont,
          iconSize: widget.iconSize,
        ),
        const SizedBox(height: 12),
        _Field(
          hint: 'Код, отправленный на вашу почту',
          controller: _code,
          keyboardType: TextInputType.number,
          prefix: Icons.verified_outlined,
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
            onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
            style: ElevatedButton.styleFrom(
              elevation: 3,
              backgroundColor: _RestorePanel._inputFill,
              foregroundColor: _RestorePanel._inputText,
              padding: EdgeInsets.symmetric(horizontal: 22, vertical: widget.fieldVPad),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(widget.fieldRadius)),
            ),
            child: Text(
              'Сменить пароль',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: widget.buttonFont),
            ),
          ),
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
        color: _RestorePanel._titleLime,
        shadows: const [Shadow(color: Color(0x40000000), offset: Offset(0, 2), blurRadius: 6)],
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
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: vPad),
        prefixIcon: prefix != null
            ? Icon(prefix, size: iconSize, color: _RestorePanel._inputText)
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
      child: Image.asset('assets/images/bolt.png', filterQuality: FilterQuality.high),
    );
  }
}
