# Cinta Métricatrónica - Aplicación Flutter

Aplicación móvil para recepción de datos de nivel y distancia desde un dispositivo ESP32 vía Bluetooth Low Energy (BLE).

## Características

- 📡 **Conexión BLE** con dispositivos ESP32
- 📊 **Medición en tiempo real** de nivel lateral, frontal y distancia
- 🔊 **Notificaciones por voz (TTS)** para cambios importantes
- 🔔 **Alertas inteligentes** con detección de cambios
- ⚙️ **Configuración personalizable** de unidades y sensibilidad
- 📱 **Interfaz moderna** y responsive

## Requisitos del Sistema

- Flutter 3.0+
- Android 8.0+ (API 26+)
- Dispositivo ESP32 con firmware compatible
- Permisos de Bluetooth y ubicación

## Configuración del ESP32

El dispositivo ESP32 debe enviar datos en formato ASCII con la siguiente estructura:

### Formato de Datos
L:valor,N:valor,D:valor\n

text

### Ejemplos:
L:0.5,N:-1.2,D:2.45\n
L:1.8,N:0.3,D:1.50\n

text

### Descripción de Campos:
- **L**: Nivel lateral en grados (float)
- **N**: Nivel frontal en grados (float)
- **D**: Distancia en metros (float)

### UUIDs BLE Requeridos:
- **Servicio**: `6E400001-B5A3-F393-E0A9-E50E24DCCA9E`
- **Característica TX** (ESP32 → App): `6E400002-B5A3-F393-E0A9-E50E24DCCA9E`
- **Característica RX** (App → ESP32): `6E400003-B5A3-F393-E0A9-E50E24DCCA9E`

## Instalación

1. **Clonar el repositorio**:
   ```bash
   git clone <repository-url>
   cd cinta_metricatronica
Instalar dependencias:

bash
flutter pub get
Ejecutar la aplicación:

bash
flutter run
Configuración
Permisos Android
Asegúrate de que tu android/app/src/main/AndroidManifest.xml incluya:

xml
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
Configuración del ESP32
Ejemplo de código Arduino para el ESP32:

cpp
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

// UUIDs del servicio BLE
#define SERVICE_UUID        "6E400001-B5A3-F393-E0A9-E50E24DCCA9E"
#define CHARACTERISTIC_UUID_TX "6E400002-B5A3-F393-E0A9-E50E24DCCA9E"
#define CHARACTERISTIC_UUID_RX "6E400003-B5A3-F393-E0A9-E50E24DCCA9E"

BLEServer *pServer;
BLEService *pService;
BLECharacteristic *pTxCharacteristic;
BLECharacteristic *pRxCharacteristic;

void setup() {
Serial.begin(115200);

// Inicializar BLE
BLEDevice::init("CintaMetricatronica");
pServer = BLEDevice::createServer();
pService = pServer->createService(SERVICE_UUID);

// Característica para transmisión (ESP32 → App)
pTxCharacteristic = pService->createCharacteristic(
CHARACTERISTIC_UUID_TX,
BLECharacteristic::PROPERTY_NOTIFY
);
pTxCharacteristic->addDescriptor(new BLE2902());

// Característica para recepción (App → ESP32)
pRxCharacteristic = pService->createCharacteristic(
CHARACTERISTIC_UUID_RX,
BLECharacteristic::PROPERTY_WRITE
);

pService->start();
pServer->getAdvertising()->start();
}

void loop() {
// Simular datos de sensores (reemplazar con lecturas reales)
float lateral = random(-200, 200) / 100.0;  // -2.0° a 2.0°
float frontal = random(-150, 150) / 100.0;  // -1.5° a 1.5°
float distancia = random(50, 500) / 100.0;  // 0.5m a 5.0m

// Formatear datos según protocolo
String data = "L:" + String(lateral, 1) + ",N:" + String(frontal, 1) + ",D:" + String(distancia, 2) + "\n";

// Enviar datos via BLE
pTxCharacteristic->setValue(data.c_str());
pTxCharacteristic->notify();

delay(1000); // Enviar cada segundo
}
Funcionalidades de Voz (TTS)
La aplicación incluye notificaciones por voz para:

✅ Valores estables: "Valores estables. Nivel lateral X grados..."

🔄 Cambios detectados: "Cambio en nivel lateral X grados, distancia Y metros"

🚨 Alertas críticas: "¡Alerta! Inclinación lateral excesiva: X grados"

📱 Estado de conexión: "Dispositivo listo para trabajar", "Conexión Bluetooth establecida"

Estructura del Proyecto
text
lib/
├── main.dart
├── blocs/
│   └── app_state_bloc.dart      # Gestión de estado global
├── models/
│   ├── measurement_data.dart    # Modelo de datos de medición
│   └── device_info.dart         # Información del dispositivo
├── services/
│   ├── ble_service.dart         # Servicio BLE
│   ├── tts_service.dart         # Servicio Text-to-Speech
│   ├── smart_notifier.dart      # Notificaciones inteligentes
│   ├── data_parser_service.dart # Procesamiento de datos
│   ├── settings_manager.dart    # Gestión de configuración
│   └── database_service.dart    # Base de datos local
├── screens/
│   ├── splash_screen.dart       # Pantalla de bienvenida
│   ├── main_screen.dart         # Pantalla principal
│   └── settings_screen.dart     # Pantalla de configuración
└── widgets/
├── connection_status.dart   # Estado de conexión
├── level_indicator.dart     # Indicador de nivel
├── distance_display.dart    # Display de distancia
├── smart_notification.dart  # Notificaciones
└── status_overview.dart     # Resumen de estado
Licencia
Este proyecto está bajo la Licencia MIT.

Soporte
Para soporte técnico o reportar issues, contactar al equipo de desarrollo.
Mg. Marcelo F. Roldán

text

## Comandos Finales

```bash
flutter clean
flutter pub get
flutter analyze