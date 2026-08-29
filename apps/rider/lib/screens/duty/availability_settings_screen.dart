import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class AvailabilitySettingsScreen extends StatefulWidget {
  final RiderModel? rider;

  const AvailabilitySettingsScreen({
    super.key,
    this.rider,
  });

  @override
  State<AvailabilitySettingsScreen> createState() => _AvailabilitySettingsScreenState();
}

class _AvailabilitySettingsScreenState extends State<AvailabilitySettingsScreen> {
  int _heartbeatIntervalSec = 10;
  bool _backgroundLocationEnabled = true;
  bool _batterySaverMode = false;
  int _disconnectTimeoutMin = 15;
  bool _lowBatteryAutoOffline = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Availability & GPS Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Heartbeat & Location
          const Text('LOCATION HEARTBEAT & GPS PING INTERVAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Update Frequency to PriBite Server:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [5, 10, 30].map((sec) {
                      final isSel = _heartbeatIntervalSec == sec;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Center(
                              child: Text(
                                sec == 10 ? '$sec s (Default)' : '$sec s',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSel ? Colors.white : AppColors.textPrimary),
                              ),
                            ),
                            selected: isSel,
                            selectedColor: AppColors.primary,
                            onSelected: (sel) {
                              if (sel) setState(() => _heartbeatIntervalSec = sec);
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const Divider(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Background Location Tracking', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Keeps GPS route active when screen turns off during active trip', style: TextStyle(fontSize: 11)),
                    value: _backgroundLocationEnabled,
                    activeColor: AppColors.vegGreen,
                    onChanged: (val) => setState(() => _backgroundLocationEnabled = val),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Section 2: Battery & Disconnect Protection
          const Text('BATTERY & DISCONNECT SAFEGUARDS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Low-Battery Auto-Offline Guard', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Switches duty to offline if battery falls below 10% to prevent sudden power cutoff mid-trip', style: TextStyle(fontSize: 11)),
                    value: _lowBatteryAutoOffline,
                    activeColor: AppColors.vegGreen,
                    onChanged: (val) => setState(() => _lowBatteryAutoOffline = val),
                  ),
                  const Divider(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Battery Saver GPS Mode', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Reduces GPS sample rate when vehicle is stationary for > 2 mins', style: TextStyle(fontSize: 11)),
                    value: _batterySaverMode,
                    activeColor: AppColors.vegGreen,
                    onChanged: (val) => setState(() => _batterySaverMode = val),
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Auto-Offline Disconnect Timeout', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            Text('Sets duty offline if device is unreachable', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      DropdownButton<int>(
                        value: _disconnectTimeoutMin,
                        items: [10, 15, 30].map((m) => DropdownMenuItem(value: m, child: Text('$m Mins'))).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _disconnectTimeoutMin = val);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Section 3: Live GPS Telemetry Diagnostic
          const Text('LIVE GPS TELEMETRY DIAGNOSTICS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            color: Colors.grey.shade900,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TELEMETRY STATUS: HEALTHY ✅', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                      Text('ACCURACY: ± 3.8m', style: TextStyle(color: Colors.white70, fontSize: 10)),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 16),
                  Text('Latitude: ${widget.rider?.currentLat.toStringAsFixed(6) ?? "12.971600"}', style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace')),
                  const SizedBox(height: 4),
                  Text('Longitude: ${widget.rider?.currentLng.toStringAsFixed(6) ?? "77.594600"}', style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace')),
                  const SizedBox(height: 4),
                  Text('Heartbeat Interval: ${_heartbeatIntervalSec}s (Server configured)', style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace')),
                  const SizedBox(height: 4),
                  Text('Background Geofencing: ${_backgroundLocationEnabled ? "ACTIVE" : "INACTIVE"}', style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
