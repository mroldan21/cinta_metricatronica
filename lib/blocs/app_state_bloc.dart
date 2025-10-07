import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import '../models/measurement_data.dart';
import '../models/device_info.dart';
import '../services/ble_service.dart';
import '../services/data_parser_service.dart';
import '../services/smart_notifier.dart';

class AppStateBloc with ChangeNotifier {
  AppState _currentState = AppState.initializing;
  MeasurementData? _currentData;
  DeviceInfo? _connectedDevice;
  final List<SmartNotification> _notifications = [];
  AppSettings _settings = AppSettings();
  final List<DiscoveredDevice> _availableDevices = []; // ← CAMBIADO a final
  
  final BleService _bleService = BleService();
  final DataParserService _dataParser = DataParserService();
  final SmartNotifier _smartNotifier = SmartNotifier();

  AppState get currentState => _currentState;
  MeasurementData? get currentData => _currentData;
  DeviceInfo? get connectedDevice => _connectedDevice;
  List<SmartNotification> get notifications => _notifications;
  AppSettings get settings => _settings;
  List<DiscoveredDevice> get availableDevices => _availableDevices;

  AppStateBloc() {
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      await _bleService.initialize();
      
      // Escuchar cambios de conexión BLE
      _bleService.connectionStream.listen(_handleConnectionChange);
      
      // Escuchar datos entrantes
      _bleService.dataStream.listen(_handleIncomingData);
      
      // Escuchar datos parseados
      _dataParser.dataStream.listen(_handleParsedData);
      
      // Escuchar notificaciones inteligentes
      _smartNotifier.notifications.listen(_handleNotification);
      
      _setState(AppState.btConnecting);
      await _startDeviceScan();
      
    } catch (e) {
      _logError('Error initializing services: $e');
      _setState(AppState.error);
    }
  }

  Future<void> _startDeviceScan() async {
    try {
      final scanSubscription = _bleService.scanForDevices().listen((device) {
        if (device.name.isNotEmpty && device.name.contains('ESP32')) {
          // Evitar duplicados
          if (!_availableDevices.any((d) => d.id == device.id)) {
            _availableDevices.add(device); // ← Esto funciona porque es final pero la lista es mutable
            notifyListeners();
          }
        }
      });
      
      // Detener scan después de 10 segundos
      Timer(const Duration(seconds: 10), () {
        scanSubscription.cancel();
        if (_availableDevices.isEmpty) {
          _addNotification(SmartNotification(
            message: 'No se encontraron dispositivos ESP32',
            type: NotificationType.connection,
            timestamp: DateTime.now(),
          ));
        }
      });
    } catch (e) {
      _logError('Error scanning devices: $e');
    }
  }

  void _handleConnectionChange(BleConnectionState state) {
    if (state == BleConnectionState.connected) {
      _setState(AppState.connected);
      _smartNotifier.notifyConnection('Conexión establecida con ESP32');
    } else if (state == BleConnectionState.disconnected) {
      _setState(AppState.btConnecting);
      _connectedDevice = null;
      _smartNotifier.notifyConnection('Conexión perdida - Reconectando...');
    } else if (state == BleConnectionState.connecting) {
      _setState(AppState.btConnecting);
    } else if (state == BleConnectionState.disconnecting) {
      _setState(AppState.btConnecting);
    }
  }

  void _handleIncomingData(String data) {
    _dataParser.processIncomingData(data);
  }

  void _handleParsedData(MeasurementData data) {
    _currentData = data;
    _smartNotifier.analyzeData(data);
    _setState(AppState.measuring);
    notifyListeners();
  }

  void _handleNotification(SmartNotification notification) {
    _notifications.insert(0, notification);
    if (_notifications.length > 10) {
      _notifications.removeLast();
    }
    notifyListeners();
  }

  Future<void> connectToDevice(DiscoveredDevice device) async {
    try {
      _setState(AppState.btConnecting);
      await _bleService.connectToDevice(device.id, device.name);
      
      _connectedDevice = DeviceInfo(
        name: device.name,
        address: device.id,
        isConnected: true,
        lastConnection: DateTime.now(),
      );
      
      _smartNotifier.notifyDevice('Dispositivo ${device.name} listo para trabajar');
      
    } catch (e) {
      _setState(AppState.error);
      _addNotification(SmartNotification(
        message: 'Error conectando al dispositivo: $e',
        type: NotificationType.connection,
        timestamp: DateTime.now(),
      ));
    }
  }

  Future<void> disconnectDevice() async {
    await _bleService.disconnect();
    _connectedDevice = null;
    _setState(AppState.btConnecting);
  }

  Future<void> scanForDevices() async {
    _availableDevices.clear(); // ← Esto funciona porque clear() modifica la lista existente
    await _startDeviceScan();
    notifyListeners();
  }

  void updateSettings(AppSettings newSettings) {
    _settings = newSettings;
    _smartNotifier.updateThresholds(
      lateral: newSettings.changeThreshold,
      frontal: newSettings.changeThreshold,
      distance: newSettings.changeThreshold / 100,
      stabilityTime: newSettings.stabilityTime,
    );
    notifyListeners();
  }

  void _setState(AppState newState) {
    _currentState = newState;
    notifyListeners();
  }

  void _addNotification(SmartNotification notification) {
    _notifications.insert(0, notification);
    if (_notifications.length > 10) {
      _notifications.removeLast();
    }
    notifyListeners();
  }

  void _logError(String message) {
    debugPrint(message);
  }

  @override
  void dispose() {
    _bleService.dispose();
    _dataParser.dispose();
    _smartNotifier.dispose();
    super.dispose();
  }
}

enum AppState {
  initializing,
  btConnecting,
  connected,
  measuring,
  error
}