import 'dart:async';
import '../models/measurement_data.dart';
import 'tts_service.dart'; // ← AÑADIR IMPORTACIÓN

class SmartNotification {
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final String? ttsMessage; // ← NUEVO CAMPO PARA TTS

  SmartNotification({
    required this.message,
    required this.type,
    required this.timestamp,
    this.ttsMessage, // ← NUEVO PARÁMETRO
  });
}

enum NotificationType {
  stable,
  changing,
  critical,
  connection,
  device
}

class SmartNotifier {
  final StreamController<SmartNotification> _notificationController = StreamController<SmartNotification>.broadcast();
  final List<MeasurementData> _history = [];
  static const int _historySize = 10;
  
  double _lateralThreshold = 0.5;
  double _frontalThreshold = 0.5;
  double _distanceThreshold = 0.01;
  int _stabilityTime = 3;
  Timer? _stabilityTimer;
  MeasurementData? _lastStableData;

  // Servicio TTS
  final TtsService _ttsService = TtsService();

  Stream<SmartNotification> get notifications => _notificationController.stream;

  void updateThresholds({
    double? lateral,
    double? frontal,
    double? distance,
    int? stabilityTime,
  }) {
    _lateralThreshold = lateral ?? _lateralThreshold;
    _frontalThreshold = frontal ?? _frontalThreshold;
    _distanceThreshold = distance ?? _distanceThreshold;
    _stabilityTime = stabilityTime ?? _stabilityTime;
  }

  void analyzeData(MeasurementData newData) {
    _history.add(newData);
    if (_history.length > _historySize) {
      _history.removeAt(0);
    }

    bool significantChange = _checkSignificantChange(newData);
    
    if (significantChange) {
      _stabilityTimer?.cancel();
      _stabilityTimer = null;
      
      final notification = SmartNotification(
        message: _getChangeMessage(newData),
        ttsMessage: _getChangeTtsMessage(newData), // ← MENSAJE TTS
        type: NotificationType.changing,
        timestamp: DateTime.now(),
      );
      
      _notificationController.add(notification);
      _speakTtsMessage(notification.ttsMessage);
      
    } else {
      if (_stabilityTimer == null) {
        _stabilityTimer = Timer(Duration(seconds: _stabilityTime), () {
          _notifyStability(newData);
        });
      }
    }

    if (_checkCriticalConditions(newData)) {
      final notification = SmartNotification(
        message: _getCriticalMessage(newData),
        ttsMessage: _getCriticalTtsMessage(newData), // ← MENSAJE TTS
        type: NotificationType.critical,
        timestamp: DateTime.now(),
      );
      
      _notificationController.add(notification);
      _speakTtsMessage(notification.ttsMessage);
    }

    _lastStableData = newData;
  }

  bool _checkSignificantChange(MeasurementData newData) {
    if (_lastStableData == null) return true;

    return (newData.lateralLevel - _lastStableData!.lateralLevel).abs() > _lateralThreshold ||
           (newData.frontalLevel - _lastStableData!.frontalLevel).abs() > _frontalThreshold ||
           (newData.distance - _lastStableData!.distance).abs() > _distanceThreshold;
  }

  bool _checkCriticalConditions(MeasurementData data) {
    return data.lateralLevel.abs() > 15.0 || 
           data.frontalLevel.abs() > 15.0 ||
           data.distance > 10.0;
  }

  String _getChangeMessage(MeasurementData newData) {
    if (_lastStableData == null) {
      return 'Dispositivo iniciado: ${newData.toString()}';
    }
    
    List<String> changes = [];
    
    if ((newData.lateralLevel - _lastStableData!.lateralLevel).abs() > _lateralThreshold) {
      changes.add('Lateral: ${_lastStableData!.lateralLevel.toStringAsFixed(1)}° → ${newData.lateralLevel.toStringAsFixed(1)}°');
    }
    
    if ((newData.frontalLevel - _lastStableData!.frontalLevel).abs() > _frontalThreshold) {
      changes.add('Frontal: ${_lastStableData!.frontalLevel.toStringAsFixed(1)}° → ${newData.frontalLevel.toStringAsFixed(1)}°');
    }
    
    if ((newData.distance - _lastStableData!.distance).abs() > _distanceThreshold) {
      changes.add('Distancia: ${_lastStableData!.distance.toStringAsFixed(2)}m → ${newData.distance.toStringAsFixed(2)}m');
    }
    
    return '¡Cambio detectado! ${changes.join(', ')}';
  }

  // NUEVO: Mensaje TTS para cambios
  String _getChangeTtsMessage(MeasurementData newData) {
    if (_lastStableData == null) {
      return 'Dispositivo iniciado. Nivel lateral ${newData.lateralLevel.toStringAsFixed(1)} grados. Nivel frontal ${newData.frontalLevel.toStringAsFixed(1)} grados. Distancia ${newData.distance.toStringAsFixed(2)} metros.';
    }
    
    List<String> changes = [];
    
    if ((newData.lateralLevel - _lastStableData!.lateralLevel).abs() > _lateralThreshold) {
      changes.add('nivel lateral ${newData.lateralLevel.toStringAsFixed(1)} grados');
    }
    
    if ((newData.frontalLevel - _lastStableData!.frontalLevel).abs() > _frontalThreshold) {
      changes.add('nivel frontal ${newData.frontalLevel.toStringAsFixed(1)} grados');
    }
    
    if ((newData.distance - _lastStableData!.distance).abs() > _distanceThreshold) {
      changes.add('distancia ${newData.distance.toStringAsFixed(2)} metros');
    }
    
    return 'Cambio en ${changes.join(", ")}';
  }

  String _getCriticalMessage(MeasurementData data) {
    List<String> alerts = [];
    
    if (data.lateralLevel.abs() > 15.0) {
      alerts.add('Inclinación lateral excesiva: ${data.lateralLevel.toStringAsFixed(1)}°');
    }
    
    if (data.frontalLevel.abs() > 15.0) {
      alerts.add('Inclinación frontal excesiva: ${data.frontalLevel.toStringAsFixed(1)}°');
    }
    
    return '¡ALERTA! ${alerts.join(' | ')}';
  }

  // NUEVO: Mensaje TTS para condiciones críticas
  String _getCriticalTtsMessage(MeasurementData data) {
    List<String> alerts = [];
    
    if (data.lateralLevel.abs() > 15.0) {
      alerts.add('¡Alerta! Inclinación lateral excesiva: ${data.lateralLevel.toStringAsFixed(1)} grados');
    }
    
    if (data.frontalLevel.abs() > 15.0) {
      alerts.add('¡Alerta! Inclinación frontal excesiva: ${data.frontalLevel.toStringAsFixed(1)} grados');
    }
    
    return alerts.join('. ');
  }

  void _notifyStability(MeasurementData data) {
    final notification = SmartNotification(
      message: 'Valores estables: Lateral ${data.lateralLevel.toStringAsFixed(1)}°, '
               'Frontal ${data.frontalLevel.toStringAsFixed(1)}°, '
               'Distancia ${data.distance.toStringAsFixed(2)}m',
      ttsMessage: 'Valores estables. Nivel lateral ${data.lateralLevel.toStringAsFixed(1)} grados. Nivel frontal ${data.frontalLevel.toStringAsFixed(1)} grados. Distancia ${data.distance.toStringAsFixed(2)} metros.', // ← MENSAJE TTS
      type: NotificationType.stable,
      timestamp: DateTime.now(),
    );
    
    _notificationController.add(notification);
    _speakTtsMessage(notification.ttsMessage);
  }

  void notifyConnection(String message) {
    final notification = SmartNotification(
      message: message,
      ttsMessage: _getConnectionTtsMessage(message), // ← MENSAJE TTS
      type: NotificationType.connection,
      timestamp: DateTime.now(),
    );
    
    _notificationController.add(notification);
    _speakTtsMessage(notification.ttsMessage);
  }

  void notifyDevice(String message) {
    final notification = SmartNotification(
      message: message,
      ttsMessage: _getDeviceTtsMessage(message), // ← MENSAJE TTS
      type: NotificationType.device,
      timestamp: DateTime.now(),
    );
    
    _notificationController.add(notification);
    _speakTtsMessage(notification.ttsMessage);
  }

  // NUEVO: Mensajes TTS para conexión
  String _getConnectionTtsMessage(String message) {
    if (message.contains('establecida')) {
      return 'Conexión Bluetooth establecida';
    } else if (message.contains('perdida')) {
      return 'Conexión Bluetooth perdida';
    } else if (message.contains('conectando')) {
      return 'Conectando dispositivo Bluetooth';
    }
    return message;
  }

  // NUEVO: Mensajes TTS para dispositivo
  String _getDeviceTtsMessage(String message) {
    if (message.contains('listo')) {
      return 'Dispositivo listo para trabajar';
    } else if (message.contains('encendido')) {
      return 'Dispositivo encendido y listo';
    }
    return message;
  }

  // NUEVO: Método para hablar mensajes TTS
  void _speakTtsMessage(String? ttsMessage) {
    if (ttsMessage != null && ttsMessage.isNotEmpty) {
      _ttsService.speak(ttsMessage);
    }
  }

  // NUEVO: Método para controlar TTS
  void setTtsEnabled(bool enabled) {
    _ttsService.setTtsEnabled(enabled);
    if (!enabled) {
      _ttsService.stop();
    }
  }

  void dispose() {
    _stabilityTimer?.cancel();
    _notificationController.close();
    _ttsService.dispose();
  }
}