import 'package:flutter/material.dart';

class CoinsTopUpDialog extends StatelessWidget {
  const CoinsTopUpDialog({
    super.key,
    required this.scale,
    required this.balance,
  });

  final double scale;
  final int balance;

  static Future<void> show(BuildContext context, {double scale = 1, int balance = 0}) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (_) => CoinsTopUpDialog(scale: scale, balance: balance),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = scale;
    const neon = Color(0xFF00FF66);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20 * s, vertical: 20 * s),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // НЕОНОВАЯ РАМКА + КАРТОЧКА
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26 * s),
              // мягкое внешнее свечение
              boxShadow: [
                BoxShadow(color: neon.withOpacity(0.35), blurRadius: 60 * s, spreadRadius: 2 * s),
                BoxShadow(color: neon.withOpacity(0.20), blurRadius: 120 * s, spreadRadius: 10 * s),
              ],
            ),
            child: Container(
              padding: EdgeInsets.all(2 * s), // толщина неоновой "окантовки"
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26 * s),
                gradient: LinearGradient(
                  colors: [neon.withOpacity(0.95), neon.withOpacity(0.55)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Container(
                padding: EdgeInsets.fromLTRB(16 * s, 40 * s, 16 * s, 16 * s),
                decoration: BoxDecoration(
                  color: const Color(0xFF4A4B4D),
                  borderRadius: BorderRadius.circular(24 * s),
                  boxShadow: const [
                    BoxShadow(color: Colors.black38, blurRadius: 20, offset: Offset(0, 10)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 16 * s),
                    _PriceRow(label: '100',      price: '4.99\$',    scale: s),
                    SizedBox(height: 10 * s),
                    _PriceRow(label: '1 тыс.',   price: '39.99\$',   scale: s),
                    SizedBox(height: 10 * s),
                    _PriceRow(label: '10 тыс.',  price: '399.99\$',  scale: s),
                    SizedBox(height: 10 * s),
                    _PriceRow(label: '100 тыс.', price: '3999.99\$', scale: s),
                    SizedBox(height: 10 * s),
                    _PriceRow(label: '500 тыс.', price: '9999.99\$', scale: s),
                    SizedBox(height: 18 * s),
                    _NeonButton(
                      scale: s,
                      text: 'Пополнить',
                      onTap: () {
                        Navigator.of(context).pop();
                        // TODO: обработка покупки
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Большая монета сверху
          Positioned(
            top: -26 * s,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset('assets/home/badge_coin.png', width: 56 * s, height: 56 * s),
            ),
          ),

          // Маленький счётчик под монетой
          Positioned(
            top: 24 * s,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10 * s, vertical: 4 * s),
                decoration: BoxDecoration(
                  color: const Color(0xFF303234),
                  borderRadius: BorderRadius.circular(20 * s),
                  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$balance',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10 * s),
                    ),
                    SizedBox(width: 4 * s),
                    Image.asset('assets/home/badge_coin.png', width: 14 * s, height: 14 * s),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.price, required this.scale});
  final String label;
  final String price;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      children: [
        Image.asset('assets/home/badge_coin.png', width: 20 * s, height: 20 * s),
        SizedBox(width: 8 * s),
        Text(
          label,
          style: TextStyle(color: Colors.white, fontSize: 14 * s, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        Text(
          price,
          style: TextStyle(color: Colors.white, fontSize: 14 * s, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _NeonButton extends StatelessWidget {
  const _NeonButton({required this.scale, required this.text, this.onTap});
  final double scale;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    const neon = Color(0xFF00FF66);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220 * s,
        height: 48 * s,
        decoration: BoxDecoration(
          color: const Color(0xFF2B2C2F),
          borderRadius: BorderRadius.circular(24 * s),
          boxShadow: [
            BoxShadow(color: neon.withOpacity(0.6), blurRadius: 22 * s, spreadRadius: 1 * s),
          ],
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E2F33), Color(0xFF222326)],
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16 * s),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24 * s,
              height: 24 * s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1D1E20),
                border: Border.all(color: neon, width: 2 * s),
              ),
              child: Icon(Icons.add, size: 16 * s, color: neon),
            ),
            SizedBox(width: 10 * s),
            Text(
              text,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16 * s),
            ),
          ],
        ),
      ),
    );
  }
}
