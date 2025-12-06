import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:math' as math;

class SimulatorScreen extends StatefulWidget {
  const SimulatorScreen({super.key});
  @override State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {  // Thêm WidgetsBindingObserver

  final DatabaseReference _db = FirebaseDatabase.instance.ref('vehicle_data');

  Map<String, double> data = {
    'speed': 0, 'yaw': 0, 'steering': 0, 'torque': 50, 'accel': 0, 'brake': 0,
  };

  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);

    // Đăng ký lắng nghe trạng thái app
    WidgetsBinding.instance.addObserver(this);

    // Load dữ liệu từ Firebase
    _db.onValue.listen((event) {
      final map = event.snapshot.value as Map<dynamic, dynamic>? ?? {};
      setState(() {
        data.update('speed', (_) => (map['speed'] ?? 0).toDouble(), ifAbsent: () => 0);
        data.update('yaw', (_) => (map['yaw'] ?? 0).toDouble(), ifAbsent: () => 0);
        data.update('steering', (_) => (map['steering'] ?? 0).toDouble(), ifAbsent: () => 0);
        data.update('torque', (_) => (map['torque'] ?? 50).toDouble(), ifAbsent: () => 50);
        data.update('accel', (_) => (map['accel'] ?? 0).toDouble(), ifAbsent: () => 0);
        data.update('brake', (_) => (map['brake'] ?? 0).toDouble(), ifAbsent: () => 0);
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Hủy đăng ký
    _glowController.dispose();
    super.dispose();
  }

  // Hàm reset toàn bộ về mặc định
  Future<void> _resetToDefault() async {
    await _db.set({
      'speed': 0,
      'yaw': 0,
      'steering': 0,
      'torque': 50,
      'accel': 0,
      'brake': 0,
    });
  }

  // Phát hiện khi app bị đóng / đưa vào background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached || state == AppLifecycleState.paused) {
      // Khi người dùng thoát app hoàn toàn hoặc chuyển sang app khác
      _resetToDefault();
    }
  }

  void _update(String key, double value) => _db.child(key).set(value);

  @override
  Widget build(BuildContext context) {
    final double speed = data['speed']!;
    final double yaw = data['yaw']!;
    final double steering = data['steering']!;
    final double accel = data['accel']!;
    final double brake = data['brake']!;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // === XE SIÊU SINH ĐỘNG ===
            Expanded(
              flex: 4,
              child: Card(
                margin: const EdgeInsets.all(12),
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: AnimatedBuilder(
                  animation: _glowController,
                  builder: (_, __) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        if (speed > 100)
                          Container(
                            width: 320,
                            height: 320,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.3 + _glowController.value * 0.4),
                                  blurRadius: 50 + _glowController.value * 40,
                                ),
                              ],
                            ),
                          ),
                        if (brake > 30)
                          Container(
                            width: 300,
                            height: 300,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.red.withOpacity(brake / 100), blurRadius: 60)],
                            ),
                          ),
                        if (accel > 30)
                          Container(
                            width: 300,
                            height: 300,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.green.withOpacity(accel / 100), blurRadius: 50)],
                            ),
                          ),

                        Transform.rotate(
                          angle: yaw * math.pi / 180,
                          child: Image.asset('assets/images/car.png', height: 200),
                        ),

                        Positioned(
                          top: 60,
                          child: Transform.rotate(
                            angle: steering * math.pi / 180,
                            child: Icon(Icons.arrow_upward, size: 56, color: Colors.orange[700]),
                          ),
                        ),

                        Positioned(
                          bottom: 30,
                          child: Text(
                            "${speed.toInt()} km/h",
                            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: speed > 120 ? Colors.red : Colors.blue[800]),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // === 6 SLIDER CHIA 2 CỘT ===
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 4.2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    _buildCompactSlider('speed', Colors.blue[700]!),
                    _buildCompactSlider('yaw', Colors.green[700]!),
                    _buildCompactSlider('steering', Colors.orange[700]!),
                    _buildCompactSlider('torque', Colors.purple[700]!),
                    _buildCompactSlider('accel', Colors.teal[700]!),
                    _buildCompactSlider('brake', Colors.red[700]!),
                  ],
                ),
              ),
            ),

            // Watermark
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                "",
                style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactSlider(String key, Color color) {
    final labels = {
      'speed': 'Speed (km/h)', 'yaw': 'Yaw Rate (°)', 'steering': 'Steering (°)',
      'torque': 'Torque (%)', 'accel': 'Accelerator (%)', 'brake': 'Brake (%)',
    };
    final max = {
      'speed': 300.0, 'yaw': 45.0, 'steering': 720.0, 'torque': 100.0, 'accel': 100.0, 'brake': 100.0,
    }[key]!;
    final min = (key == 'yaw' || key == 'steering') ? -max : 0.0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(labels[key]!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 6),
            Slider(
              value: data[key]!,
              min: min,
              max: max,
              activeColor: color,
              inactiveColor: color.withOpacity(0.2),
              thumbColor: color,
              onChanged: (v) => setState(() => _update(key, v)),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "${data[key]!.toStringAsFixed(1)}${key == 'speed' ? ' km/h' : key == 'yaw' || key == 'steering' ? '°' : '%'}",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}