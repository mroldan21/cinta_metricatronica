class AppConstants {
  static const String appName = 'Cinta Métricatrónica';
  static const String appVersion = '1.0.0';
  
  // Bluetooth
  static const String targetDeviceName = 'ESP32';
  static const int connectionTimeout = 30; // segundos
  static const int reconnectInterval = 5; // segundos
  
  // Umbrales por defecto
  static const double defaultLateralThreshold = 0.5; // grados
  static const double defaultFrontalThreshold = 0.5; // grados
  static const double defaultDistanceThreshold = 0.01; // metros
  static const int defaultStabilityTime = 3; // segundos
  
  // Valores críticos
  static const double criticalAngle = 15.0; // grados
  static const double criticalDistance = 10.0; // metros
  
  // Formatos
  static const String dateFormat = 'dd/MM/yyyy HH:mm:ss';
  static const String timeFormat = 'HH:mm:ss';
  
  // Colores
  static const int primaryColor = 0xFF1976D2;
  static const int secondaryColor = 0xFF42A5F5;
  static const int successColor = 0xFF4CAF50;
  static const int warningColor = 0xFFFF9800;
  static const int errorColor = 0xFFF44336;
}

class BluetoothConstants {
  static const String serviceUuid = '00001101-0000-1000-8000-00805F9B34FB';
  static const int baudRate = 115200;
  static const String terminator = '\n';
}

class DataFormats {
  static const String measurementFormat = 'L:value,N:value,D:value';
  static const String commandFormat = 'CMD:value';
}

class NotificationMessages {
  static const String deviceReady = 'Dispositivo listo para trabajar';
  static const String connected = 'Conexión Bluetooth establecida';
  static const String disconnected = 'Conexión Bluetooth perdida';
  static const String connecting = 'Conectando al dispositivo...';
  static const String errorConnection = 'Error en la conexión';
}