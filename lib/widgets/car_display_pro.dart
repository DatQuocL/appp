import 'dart:math' as math;
import 'package:flutter/material.dart';

class CarDisplayPro extends StatelessWidget {
  final double speed;
  final double yaw;
  final double steering;

  const CarDisplayPro({super.key, required this.speed, required this.yaw, required this.steering});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow ring
        Container(
          width: 320,
          height: 320,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [Colors.cyanAccent.withOpacity(0.4), Colors.transparent]),
          ),
        ),

        // Speed gauge ring
        if (speed > 0)
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: speed / 300),
            duration: const Duration(milliseconds: 500),
            builder: (_, double value, __) {
              return CircularProgressIndicator(
                value: value,
                strokeWidth: 12,
                backgroundColor: Colors.grey[200],
                color: Colors.cyanAccent,
              );
            },
          ),

        // Car
        Transform.rotate(
          angle: yaw * math.pi / 180,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.cyanAccent.withOpacity(speed > 50 ? 0.9 : 0.5),
                  blurRadius: speed > 100 ? 60 : 30,
                  spreadRadius: speed > 100 ? 20 : 5,
                ),
              ],
            ),
            child: Image.asset('assets/images/car.png', height: 180),
          ),
        ),

        // Steering arrow
        Transform.rotate(
          angle: steering * math.pi / 180,
          child: const Icon(Icons.arrow_upward, size: 80, color: Colors.redAccent),
        ),

        // Speed text
        Positioned(
          bottom: 30,
          child: Text(
            "${speed.toInt()}",
            style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
          ),
        ),
        const Positioned(bottom: 10, child: Text("km/h", style: TextStyle(color: Colors.grey))),
      ],
    );
  }
}