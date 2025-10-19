import 'package:flutter/material.dart';

class Pedals extends StatelessWidget {
  final VoidCallback? onGasDown;
  final VoidCallback? onGasUp;
  final VoidCallback? onBrakeDown;
  final VoidCallback? onBrakeUp;

  const Pedals({super.key, this.onGasDown, this.onGasUp, this.onBrakeDown, this.onBrakeUp});

  @override
  Widget build(BuildContext context) {
    // TODO: Implement press/hold logic with GestureDetector onTapDown/onTapUp
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Pedal(label: 'Brake'),
        _Pedal(label: 'Gas'),
      ],
    );
  }
}

class _Pedal extends StatelessWidget {
  final String label;
  const _Pedal({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(label),
    );
  }
}