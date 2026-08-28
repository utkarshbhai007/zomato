import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'location_permission_dialog.dart';

class DutyToggleBar extends StatefulWidget {
  final RiderModel? rider;
  final RiderRepository? riderRepo;
  final bool isOnline;
  final Function(bool newStatus) onToggleOnline;
  final VoidCallback? onOpenSettings;

  const DutyToggleBar({
    super.key,
    this.rider,
    this.riderRepo,
    required this.isOnline,
    required this.onToggleOnline,
    this.onOpenSettings,
  });

  @override
  State<DutyToggleBar> createState() => _DutyToggleBarState();
}

class _DutyToggleBarState extends State<DutyToggleBar> {
  int _batteryLevel = 85;
  bool _isNetworkConnected = true;
  bool _hasForegroundLocation = true;
  bool _hasBackgroundLocation = true;
  int _heartbeatCount = 0;
  DateTime? _lastHeartbeatAt;
  Timer? _heartbeatTimer;
  bool _isAutoOfflineTriggered = false;

  @override
  void initState() {
    super.initState();
    if (widget.isOnline) {
      _startHeartbeat();
    }
  }

  @override
  void didUpdateWidget(covariant DutyToggleBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOnline != widget.isOnline) {
      if (widget.isOnline) {
        _isAutoOfflineTriggered = false;
        _startHeartbeat();
      } else {
        _stopHeartbeat();
      }
    }
  }

  @override
  void dispose() {
    _stopHeartbeat();
    super.dispose();
  }

  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!mounted) return;
      setState(() {
        _heartbeatCount++;
        _lastHeartbeatAt = DateTime.now();
      });
      if (widget.rider != null && widget.riderRepo != null) {
        widget.riderRepo!.updateRiderLocation(
          widget.rider!.uid,
          12.9716 + (_heartbeatCount * 0.0001),
          77.5946 + (_heartbeatCount * 0.0001),
        );
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void _showPreShiftChecklist() {
    bool helmetChecked = true;
    bool batteryChecked = true;
    bool vehicleChecked = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Pre-Shift Safety Check 🛡️', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 8),
                const Text('Please confirm your safety readiness before going online:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 12),

                CheckboxListTile(
                  title: const Text('Safety Helmet & Riding Gear Worn', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Mandatory for personal safety and insurance compliance', style: TextStyle(fontSize: 11)),
                  value: helmetChecked,
                  activeColor: AppColors.vegGreen,
                  onChanged: (v) => setModalState(() => helmetChecked = v ?? false),
                ),
                CheckboxListTile(
                  title: const Text('Phone Battery Sufficient (> 20%)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: Text('Current Battery: $_batteryLevel%', style: const TextStyle(fontSize: 11)),
                  value: batteryChecked,
                  activeColor: AppColors.vegGreen,
                  onChanged: (v) => setModalState(() => batteryChecked = v ?? false),
                ),
                CheckboxListTile(
                  title: const Text('Vehicle Fuel / EV Battery Checked', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Ensure sufficient range for order fulfillment', style: TextStyle(fontSize: 11)),
                  value: vehicleChecked,
                  activeColor: AppColors.vegGreen,
                  onChanged: (v) => setModalState(() => vehicleChecked = v ?? false),
                ),
                const SizedBox(height: 16),

                AppButton(
                  text: 'CONFIRM & GO ONLINE ➔',
                  onPressed: () {
                    if (helmetChecked && batteryChecked && vehicleChecked) {
                      Navigator.pop(ctx);
                      _checkPermissionsAndGoOnline();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please complete all safety checks to go online.')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _checkPermissionsAndGoOnline() {
    if (!_hasForegroundLocation) {
      LocationPermissionDialog.show(
        context,
        permissionType: LocationPermissionType.foreground,
        onGrant: () {
          setState(() => _hasForegroundLocation = true);
          _checkBackgroundAndProceed();
        },
        onDeny: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foreground location is required to receive delivery orders.')),
          );
        },
      );
    } else {
      _checkBackgroundAndProceed();
    }
  }

  void _checkBackgroundAndProceed() {
    if (!_hasBackgroundLocation) {
      LocationPermissionDialog.show(
        context,
        permissionType: LocationPermissionType.background,
        onGrant: () {
          setState(() => _hasBackgroundLocation = true);
          widget.onToggleOnline(true);
        },
        onDeny: () {
          widget.onToggleOnline(true); // Proceed with foreground only
        },
      );
    } else {
      widget.onToggleOnline(true);
    }
  }

  void _simulateProlongedDisconnect() {
    setState(() {
      _isAutoOfflineTriggered = true;
    });
    widget.onToggleOnline(false);
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = widget.isOnline;

    return Column(
      children: [
        // Main Duty Bar Card
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
            ],
            border: Border.all(color: isOnline ? AppColors.vegGreen.withOpacity(0.4) : Colors.grey.shade300, width: 1.5),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isOnline ? AppColors.vegGreen : AppColors.nonVegRed,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOnline ? 'DUTY STATUS: ONLINE' : 'DUTY STATUS: OFFLINE',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isOnline ? AppColors.vegGreen : AppColors.nonVegRed,
                            ),
                          ),
                          Text(
                            isOnline ? 'Ready to accept nearby orders' : 'Not receiving delivery jobs',
                            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: isOnline,
                    activeColor: AppColors.vegGreen,
                    onChanged: (val) {
                      if (val) {
                        _showPreShiftChecklist();
                      } else {
                        widget.onToggleOnline(false);
                      }
                    },
                  ),
                ],
              ),
              const Divider(height: 14),

              // Diagnostics & telemetry strip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // GPS Status
                  Row(
                    children: [
                      Icon(Icons.gps_fixed, size: 14, color: _hasForegroundLocation ? AppColors.vegGreen : AppColors.nonVegRed),
                      const SizedBox(width: 4),
                      Text(_hasBackgroundLocation ? 'GPS High-Acc' : 'Foreground GPS', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),

                  // Battery level pill
                  Row(
                    children: [
                      Icon(
                        _batteryLevel > 20 ? Icons.battery_charging_full : Icons.battery_alert,
                        size: 14,
                        color: _batteryLevel > 20 ? AppColors.vegGreen : AppColors.nonVegRed,
                      ),
                      const SizedBox(width: 4),
                      Text('$_batteryLevel%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _batteryLevel > 20 ? AppColors.textPrimary : AppColors.nonVegRed)),
                    ],
                  ),

                  // Network status
                  Row(
                    children: [
                      Icon(Icons.wifi, size: 14, color: _isNetworkConnected ? AppColors.vegGreen : AppColors.nonVegRed),
                      const SizedBox(width: 4),
                      Text(_isNetworkConnected ? '4G/5G' : 'Offline', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),

                  // Heartbeat count
                  if (isOnline)
                    Row(
                      children: [
                        const Icon(Icons.favorite, size: 12, color: AppColors.primary),
                        const SizedBox(width: 3),
                        Text('Ping #$_heartbeatCount', style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ],
                    ),

                  if (widget.onOpenSettings != null)
                    InkWell(
                      onTap: widget.onOpenSettings,
                      child: const Icon(Icons.settings_outlined, size: 16, color: AppColors.textSecondary),
                    ),
                ],
              ),
            ],
          ),
        ),

        // Auto-offline prolonged disconnect banner
        if (_isAutoOfflineTriggered)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.shade400),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Auto-Offline triggered due to prolonged inactivity / disconnect (>15m) to protect dispatch.',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _isAutoOfflineTriggered = false);
                    _showPreShiftChecklist();
                  },
                  child: const Text('RESUME', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary)),
                ),
              ],
            ),
          ),

        // Low Battery Banner Simulation
        if (_batteryLevel < 20)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.nonVegRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.nonVegRed.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.battery_alert, color: AppColors.nonVegRed, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Battery below 15%! Connect charger to prevent auto-offline.',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.nonVegRed),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
