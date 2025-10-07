import 'package:flutter/material.dart';

class DeviceInfo {
  final String name;
  final String address;
  final bool isConnected;
  final DateTime? lastConnection;

  DeviceInfo({
    required this.name,
    required this.address,
    this.isConnected = false,
    this.lastConnection,
  });

  DeviceInfo copyWith({
    String? name,
    String? address,
    bool? isConnected,
    DateTime? lastConnection,
  }) {
    return DeviceInfo(
      name: name ?? this.name,
      address: address ?? this.address,
      isConnected: isConnected ?? this.isConnected,
      lastConnection: lastConnection ?? this.lastConnection,
    );
  }
}

class AppSettings {
  final DistanceUnit distanceUnit;
  final AngleUnit angleUnit;
  final double changeThreshold;
  final int stabilityTime;
  final bool soundEnabled;
  final ThemeMode themeMode;

  AppSettings({
    this.distanceUnit = DistanceUnit.meters,
    this.angleUnit = AngleUnit.degrees,
    this.changeThreshold = 0.5,
    this.stabilityTime = 3,
    this.soundEnabled = true,
    this.themeMode = ThemeMode.light,
  });

  AppSettings copyWith({
    DistanceUnit? distanceUnit,
    AngleUnit? angleUnit,
    double? changeThreshold,
    int? stabilityTime,
    bool? soundEnabled,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      distanceUnit: distanceUnit ?? this.distanceUnit,
      angleUnit: angleUnit ?? this.angleUnit,
      changeThreshold: changeThreshold ?? this.changeThreshold,
      stabilityTime: stabilityTime ?? this.stabilityTime,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

enum DistanceUnit { meters, feet }
enum AngleUnit { degrees, radians }

// ELIMINAR BleDeviceInfo y BleConnectionState de aquí
// Ya están definidos en ble_service.dart