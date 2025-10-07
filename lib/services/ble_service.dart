import 'dart:async';
// import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

// Definir el enum AL PRINCIPIO del archivo
enum BleConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting
}

class BleService {
  static final BleService _instance = BleService._internal();
  factory BleService() => _instance;
  BleService._internal();

  final FlutterReactiveBle _ble = FlutterReactiveBle();
  StreamSubscription<ConnectionStateUpdate>? _connection;
  StreamSubscription<List<int>>? _dataSubscription;
  final StreamController<String> _dataStreamController = StreamController<String>.broadcast();
  final StreamController<BleConnectionState> _connectionController = StreamController<BleConnectionState>.broadcast();

  Stream<String> get dataStream => _dataStreamController.stream;
  Stream<BleConnectionState> get connectionStream => _connectionController.stream;

  bool _isConnected = false;
  bool get isConnected => _isConnected;
  String? _connectedDeviceId;

  // UUIDs para comunicación serial (estándar para dispositivos ESP32 BLE)
  final Uuid serviceUuid = Uuid.parse("6E400001-B5A3-F393-E0A9-E50E24DCCA9E");
  final Uuid txCharacteristicUuid = Uuid.parse("6E400002-B5A3-F393-E0A9-E50E24DCCA9E"); // TX desde ESP32
  final Uuid rxCharacteristicUuid = Uuid.parse("6E400003-B5A3-F393-E0A9-E50E24DCCA9E"); // RX hacia ESP32

  Future<void> initialize() async {
    try {
      final bleStatus = _ble.status;
      debugPrint('BLE Status: $bleStatus');
    } catch (e) {
      debugPrint('Error initializing BLE: $e');
    }
  }

  Stream<DiscoveredDevice> scanForDevices() {
    return _ble.scanForDevices(withServices: [serviceUuid]);
  }

  Future<void> connectToDevice(String deviceId, String deviceName) async {
    try {
      _connectionController.add(BleConnectionState.connecting);
      
      _connection = _ble
          .connectToDevice(
            id: deviceId,
            servicesWithCharacteristicsToDiscover: {
              serviceUuid: [txCharacteristicUuid, rxCharacteristicUuid]
            },
            connectionTimeout: const Duration(seconds: 15),
          )
          .listen(
            (ConnectionStateUpdate update) {
              switch (update.connectionState) {
                case DeviceConnectionState.connected:
                  _isConnected = true;
                  _connectedDeviceId = deviceId;
                  _connectionController.add(BleConnectionState.connected);
                  _listenToCharacteristic(deviceId);
                  debugPrint('Connected to device: $deviceName');
                  break;
                case DeviceConnectionState.disconnected:
                  _isConnected = false;
                  _connectedDeviceId = null;
                  _connectionController.add(BleConnectionState.disconnected);
                  debugPrint('Disconnected from device: $deviceName');
                  break;
                case DeviceConnectionState.connecting:
                  _connectionController.add(BleConnectionState.connecting);
                  debugPrint('Connecting to device: $deviceName');
                  break;
                case DeviceConnectionState.disconnecting:
                  _connectionController.add(BleConnectionState.disconnecting);
                  debugPrint('Disconnecting from device: $deviceName');
                  break;
              }
            },
            onError: (Object error) {
              _isConnected = false;
              _connectedDeviceId = null;
              _connectionController.add(BleConnectionState.disconnected);
              debugPrint('Connection error: $error');
            },
          );
    } catch (e) {
      _isConnected = false;
      _connectedDeviceId = null;
      _connectionController.add(BleConnectionState.disconnected);
      debugPrint('Error connecting to device: $e');
      rethrow;
    }
  }

  void _listenToCharacteristic(String deviceId) {
    _dataSubscription = _ble
        .subscribeToCharacteristic(
          QualifiedCharacteristic(
            serviceId: serviceUuid,
            characteristicId: txCharacteristicUuid,
            deviceId: deviceId,
          ),
        )
        .listen(
          (data) {
            if (data.isNotEmpty) {
              String incomingData = String.fromCharCodes(data);
              _dataStreamController.add(incomingData);
            }
          },
          onError: (dynamic error) {
            debugPrint('Error in data subscription: $error');
          },
        );
  }

  Future<void> sendData(String data) async {
    if (!_isConnected || _connectedDeviceId == null) {
      debugPrint('Cannot send data: Not connected');
      return;
    }

    try {
      await _ble.writeCharacteristicWithResponse(
        QualifiedCharacteristic(
          serviceId: serviceUuid,
          characteristicId: rxCharacteristicUuid,
          deviceId: _connectedDeviceId!,
        ),
        value: Uint8List.fromList(data.codeUnits),
      );
    } catch (e) {
      debugPrint('Error sending data: $e');
    }
  }

  Future<void> disconnect() async {
    await _dataSubscription?.cancel();
    await _connection?.cancel();
    _isConnected = false;
    _connectedDeviceId = null;
    _connectionController.add(BleConnectionState.disconnected);
  }

  void dispose() {
    _dataSubscription?.cancel();
    _connection?.cancel();
    _dataStreamController.close();
    _connectionController.close();
  }
}