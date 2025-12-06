import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:async';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});
  @override State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  final DatabaseReference _db = FirebaseDatabase.instance.ref('vehicle_data');

  List<FlSpot> speedSpots = [];
  List<FlSpot> yawSpots = [];
  List<FlSpot> steeringSpots = [];
  double currentTime = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      setState(() => currentTime += 0.5);
    });

    _db.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>? ?? {};
      final speed = (data['speed'] ?? 0).toDouble();
      final yaw = (data['yaw'] ?? 0).toDouble();
      final steering = (data['steering'] ?? 0).toDouble();

      setState(() {
        const maxPoints = 60;
        if (speedSpots.length > maxPoints) speedSpots.removeAt(0);
        if (yawSpots.length > maxPoints) yawSpots.removeAt(0);
        if (steeringSpots.length > maxPoints) steeringSpots.removeAt(0);

        speedSpots.add(FlSpot(currentTime, speed));
        yawSpots.add(FlSpot(currentTime, yaw));
        steeringSpots.add(FlSpot(currentTime, steering * 5)); // ×5 cho dễ nhìn
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Real-time Vehicle Dynamics",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 24),

                _buildChart("SPEED (km/h)", speedSpots, Colors.blue[700]!, 300),
                const SizedBox(height: 16),
                _buildChart("YAW RATE (°)", yawSpots, Colors.green[700]!, 50),
                const SizedBox(height: 16),
                _buildChart("STEERING ×5 (°)", steeringSpots, Colors.orange[700]!, 400),

                const SizedBox(height: 100), // chừa chỗ cho watermark
              ],
            ),
          ),

          // Watermark góc dưới phải
          const Positioned(
            bottom: 20,
            right: 24,
            child: Text(
              "",
              style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(String title, List<FlSpot> spots, Color color, double maxY) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey, width: 0.5)),
                  minX: spots.isEmpty ? 0 : spots.first.x,
                  maxX: spots.isEmpty ? 10 : spots.last.x,
                  minY: 0,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots.isEmpty ? [const FlSpot(0, 0)] : spots,
                      isCurved: true,
                      color: color,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: true, color: color.withOpacity(0.1)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}