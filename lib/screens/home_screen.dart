import 'package:flutter/material.dart';
import 'charts_screen.dart';
import 'simulator_screen.dart';
import 'login_screen.dart';
import 'package:firebase_database/firebase_database.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final List<Widget> _screens = [const ChartsScreen(), const SimulatorScreen()];
  final List<String> _titles = ["DATA MONITORING", "CONTROL PANEL"];

  void _resetAll() async {
    await FirebaseDatabase.instance.ref('vehicle_data').set({
      'speed': 0, 'yaw': 0, 'steering': 0, 'torque': 50, 'accel': 0, 'brake': 0,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("All parameters reset to default"), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        leading: IconButton(
          icon: const Icon(Icons.logout, color: Colors.red),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _resetAll,
            icon: const Icon(Icons.refresh, color: Colors.red),
            label: const Text("RESET ALL", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: Colors.blue[700],
        unselectedItemColor: Colors.grey[600],
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.monitor_heart), label: "Monitoring"),
          BottomNavigationBarItem(icon: Icon(Icons.settings_input_composite), label: "Control"),
        ],
      ),
    );
  }
}