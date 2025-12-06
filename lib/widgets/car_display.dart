import 'package:flutter/material.dart';
import 'dart:math' as math;

class CarDisplay extends StatelessWidget {
  final double yaw;
  final double steering;
  final double speed;

  const CarDisplay({
    super.key,
    required this.yaw,
    required this.steering,
    required this.speed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        boxShadow: speed > 0
            ? [BoxShadow(color: Colors.cyanAccent.withOpacity(0.5), blurRadius: 20)] // Glow neon khi speed > 0
            : null,
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Hình xe xoay theo yaw
            Transform.rotate(
              angle: yaw * math.pi / 180, // Chuyển độ sang radian
              child: Icon(Icons.directions_car, size: 100, color: Colors.cyanAccent),
            ),
            // Icon steering xoay theo steering angle
            Positioned(
              top: 20,
              child: Transform.rotate(
                angle: steering * math.pi / 180,
                child: const Icon(Icons.navigation, size: 40, color: Colors.cyanAccent),
              ),
            ),
            // Hiển thị speed ở dưới
            Positioned(
              bottom: 10,
              child: Text(
                '${speed.toStringAsFixed(0)} km/h',
                style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}