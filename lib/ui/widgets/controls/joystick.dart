import 'package:flutter/material.dart';

typedef JoystickChanged = void Function(Offset delta);

class Joystick extends StatelessWidget {
  final JoystickChanged? onChanged;
  final VoidCallback? onRelease;
  const Joystick({super.key, this.onChanged, this.onRelease});

  @override
  Widget build(BuildContext context) {
    // TODO: Implement real joystick with GestureDetector and CustomPainter
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black12),
      ),
      alignment: Alignment.center,
      child: const Text('Joystick'),
    );
  }
}