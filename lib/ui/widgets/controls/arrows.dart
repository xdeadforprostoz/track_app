import 'package:flutter/material.dart';

class ArrowPad extends StatelessWidget {
  final VoidCallback? onLeft;
  final VoidCallback? onRight;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  const ArrowPad({super.key, this.onLeft, this.onRight, this.onUp, this.onDown});

  @override
  Widget build(BuildContext context) {
    // TODO: Implement proper layout and callbacks
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Arrow('Up', onUp),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Arrow('Left', onLeft),
            const SizedBox(width: 16),
            _Arrow('Right', onRight),
          ],
        ),
        _Arrow('Down', onDown),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _Arrow(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 48,
        alignment: Alignment.center,
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(label),
      ),
    );
  }
}