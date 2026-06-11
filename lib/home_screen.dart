import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:geolocator/geolocator.dart';
import 'notification_services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool _monitoring = false;
  bool _alertReceived = false;
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2))..repeat(reverse: true);
    _waveAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
        CurvedAnimation(parent: _waveController, curve: Curves.easeInOut));
    _registerUser();
    _listenForAlerts();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  Future<void> _registerUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final token = await FirebaseMessaging.instance.getToken();
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied)
      perm = await Geolocator.requestPermission();
    final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    await FirebaseFirestore.instance
        .collection('public_users').doc(uid).set({
      'fcmToken': token,
      'latitude': pos.latitude,
      'longitude': pos.longitude,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    setState(() => _monitoring = true);
  }

  void _listenForAlerts() {
    FirebaseFirestore.instance
        .collection('driver_alerts')
        .where('active', isEqualTo: true)
        .snapshots()
        .listen((snap) {
      if (snap.docs.isNotEmpty) {
        setState(() => _alertReceived = true);
        NotificationService.showNotification(
          title: '🚨 Emergency Alert!',
          body: 'An ambulance is nearby! Please clear the way!',
        );
      } else {
        setState(() => _alertReceived = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _alertReceived
                ? [const Color(0xFF7B0000), const Color(0xFFB71C1C), const Color(0xFFFF5252)]
                : [const Color(0xFF1A1A2E), const Color(0xFF16213E), const Color(0xFF0F3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.shield,
                              color: Colors.white, size: 24)),
                      const SizedBox(width: 12),
                      const Text('EMERGENCY ALERT',
                          style: TextStyle(color: Colors.white,
                              fontSize: 16, fontWeight: FontWeight.bold,
                              letterSpacing: 1.5)),
                    ]),
                    GestureDetector(
                        onTap: () => FirebaseAuth.instance.signOut(),
                        child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.logout,
                                color: Colors.white, size: 22))),
                  ],
                ),
              ),
              const Spacer(),
              // Main Status Circle
              AnimatedBuilder(
                animation: _waveAnimation,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer wave
                      Container(
                        width: 240 * _waveAnimation.value,
                        height: 240 * _waveAnimation.value,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (_alertReceived
                                ? Colors.red : Colors.green)
                                .withOpacity(0.1)),
                      ),
                      // Middle wave
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (_alertReceived
                                ? Colors.red : Colors.green)
                                .withOpacity(0.15)),
                      ),
                      // Inner circle
                      Container(
                        width: 160, height: 160,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: _alertReceived
                                ? [const Color(0xFFFF5252), const Color(0xFFB71C1C)]
                                : [const Color(0xFF00E676), const Color(0xFF1B5E20)]),
                            boxShadow: [BoxShadow(
                                color: (_alertReceived
                                    ? Colors.red : Colors.green)
                                    .withOpacity(0.5),
                                blurRadius: 30, spreadRadius: 5)]),
                        child: Icon(
                            _alertReceived
                                ? Icons.warning_rounded
                                : Icons.notifications_active,
                            color: Colors.white, size: 70),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 36),
              // Status Text
              Text(
                  _alertReceived
                      ? '🚨 AMBULANCE NEARBY!'
                      : _monitoring ? '✅ YOU ARE PROTECTED' : '⏳ SETTING UP...',
                  style: TextStyle(
                      color: _alertReceived ? Colors.yellow : Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5)),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                    _alertReceived
                        ? 'Please clear the road immediately!'
                        : 'You will be alerted instantly when an ambulance activates emergency mode near you.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14, height: 1.6)),
              ),
              const Spacer(),
              // Info Cards
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.15))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statusItem(Icons.location_on,
                          _monitoring ? 'Registered' : 'Locating...',
                          _monitoring ? Colors.greenAccent : Colors.orange),
                      _divider(),
                      _statusItem(Icons.wifi,
                          'Live', Colors.greenAccent),
                      _divider(),
                      _statusItem(Icons.notifications_active,
                          'Active', Colors.greenAccent),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusItem(IconData icon, String label, Color color) {
    return Column(children: [
      Icon(icon, color: color, size: 24),
      const SizedBox(height: 4),
      Text(label, style: TextStyle(
          color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _divider() {
    return Container(width: 1, height: 40,
        color: Colors.white.withOpacity(0.2));
  }
}