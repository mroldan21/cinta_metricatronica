import 'package:shared_preferences/shared_preferences.dart';
import '../models/device_info.dart';
import 'package:flutter/material.dart';

class SettingsManager {
  static final SettingsManager _instance = SettingsManager._internal();
  factory SettingsManager() => _instance;
  SettingsManager._internal();

  static const String _distanceUnitKey = 'distance_unit';
  static const String _angleUnitKey = 'angle_unit';
  static const String _changeThresholdKey = 'change_threshold';
  static const String _stabilityTimeKey = 'stability_time';
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _themeModeKey = 'theme_mode';
  static const String _lastDeviceKey = 'last_device';
  static const String _lastDeviceNameKey = 'last_device_name';

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    return AppSettings(
      distanceUnit: DistanceUnit.values[
        prefs.getInt(_distanceUnitKey) ?? DistanceUnit.meters.index
      ],
      angleUnit: AngleUnit.values[
        prefs.getInt(_angleUnitKey) ?? AngleUnit.degrees.index
      ],
      changeThreshold: prefs.getDouble(_changeThresholdKey) ?? 0.5,
      stabilityTime: prefs.getInt(_stabilityTimeKey) ?? 3,
      soundEnabled: prefs.getBool(_soundEnabledKey) ?? true,
      themeMode: ThemeMode.values[
        prefs.getInt(_themeModeKey) ?? ThemeMode.light.index
      ],
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setInt(_distanceUnitKey, settings.distanceUnit.index);
    await prefs.setInt(_angleUnitKey, settings.angleUnit.index);
    await prefs.setDouble(_changeThresholdKey, settings.changeThreshold);
    await prefs.setInt(_stabilityTimeKey, settings.stabilityTime);
    await prefs.setBool(_soundEnabledKey, settings.soundEnabled);
    await prefs.setInt(_themeModeKey, settings.themeMode.index);
  }

  Future<DeviceInfo?> getLastConnectedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final address = prefs.getString(_lastDeviceKey);
    final name = prefs.getString(_lastDeviceNameKey);
    
    if (address != null && name != null) {
      return DeviceInfo(
        name: name,
        address: address,
        isConnected: false,
        lastConnection: DateTime.now(),
      );
    }
    return null;
  }

  Future<void> saveLastConnectedDevice(DeviceInfo device) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastDeviceKey, device.address);
    await prefs.setString(_lastDeviceNameKey, device.name);
  }

  Future<void> clearLastConnectedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastDeviceKey);
    await prefs.remove(_lastDeviceNameKey);
  }
}