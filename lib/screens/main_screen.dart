import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../blocs/app_state_bloc.dart';
import '../widgets/connection_status.dart';
import '../widgets/level_indicator.dart';
import '../widgets/distance_display.dart';
import '../widgets/smart_notification.dart';
import 'settings_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cinta Métricatrónica'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<AppStateBloc>(
        builder: (context, bloc, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Estado de conexión
                ConnectionStatusWidget(
                  isConnected: bloc.connectedDevice != null,
                  deviceName: bloc.connectedDevice?.name ?? 'Desconectado',
                  onReconnect: () => _reconnect(bloc), // ← CAMBIADO: pasar bloc directamente
                ),
                
                const SizedBox(height: 20),
                
                // Indicadores de nivel
                Row(
                  children: [
                    Expanded(
                      child: LevelIndicatorWidget(
                        level: bloc.currentData?.lateralLevel ?? 0.0,
                        label: 'Lateral',
                        isStable: bloc.currentData?.isStable ?? false,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LevelIndicatorWidget(
                        level: bloc.currentData?.frontalLevel ?? 0.0,
                        label: 'Frontal',
                        isStable: bloc.currentData?.isStable ?? false,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Display de distancia
                DistanceDisplayWidget(
                  distance: bloc.currentData?.distance ?? 0.0,
                  unit: bloc.settings.distanceUnit,
                ),
                
                const SizedBox(height: 20),
                
                // Notificaciones inteligentes
                Expanded(
                  child: SmartNotificationWidget(
                    notifications: bloc.notifications,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _reconnect(AppStateBloc bloc) { // ← CAMBIADO: recibir bloc como parámetro
    // Lógica de reconexión se maneja automáticamente en el bloc
    // Podemos forzar una nueva búsqueda si es necesario
  }
}