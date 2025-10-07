import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:provider/provider.dart';
import '../blocs/app_state_bloc.dart';
import '../models/device_info.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AppStateBloc>(
        builder: (context, bloc, child) {
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildConnectionSection(bloc),
              const SizedBox(height: 20),
              _buildUnitsSection(bloc),
              const SizedBox(height: 20),
              _buildSensitivitySection(bloc),
              const SizedBox(height: 20),
              _buildAppearanceSection(bloc),
              const SizedBox(height: 20),
              _buildAboutSection(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildConnectionSection(AppStateBloc bloc) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Conexión Bluetooth',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (bloc.connectedDevice != null) ...[
              ListTile(
                leading: const Icon(Icons.bluetooth_connected, color: Colors.green),
                title: const Text('Dispositivo Conectado'),
                subtitle: Text(bloc.connectedDevice!.name),
                trailing: IconButton(
                  icon: const Icon(Icons.link_off, color: Colors.red),
                  onPressed: () => bloc.disconnectDevice(),
                ),
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Icons.bluetooth_disabled, color: Colors.red),
                title: const Text('Sin Conexión'),
                subtitle: const Text('Buscando dispositivo ESP32...'),
                trailing: IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.blue),
                  onPressed: () => _scanDevices(bloc),
                ),
              ),
            ],
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _showAvailableDevices(bloc),
              icon: const Icon(Icons.devices),
              label: const Text('Ver Dispositivos Disponibles'),
            ),
            if (bloc.availableDevices.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Dispositivos Encontrados:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...bloc.availableDevices.map((device) => ListTile(
                leading: const Icon(Icons.bluetooth, size: 20),
                title: Text(device.name.isEmpty ? 'Dispositivo Desconocido' : device.name),
                subtitle: Text('ID: ${device.id.substring(0, 8)}...'),
                trailing: bloc.connectedDevice?.address == device.id
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  bloc.connectToDevice(device);
                  Navigator.of(context).pop();
                },
              )), // ← CORREGIDO: eliminado .toList() innecesario
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUnitsSection(AppStateBloc bloc) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unidades de Medida',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Unidad de Distancia'),
              subtitle: const Text('Selecciona metros o pies'),
              trailing: DropdownButton<DistanceUnit>(
                value: bloc.settings.distanceUnit,
                onChanged: (DistanceUnit? newValue) {
                  if (newValue != null) {
                    bloc.updateSettings(
                      bloc.settings.copyWith(distanceUnit: newValue),
                    );
                  }
                },
                items: const [
                  DropdownMenuItem(
                    value: DistanceUnit.meters,
                    child: Text('Metros (m)'),
                  ),
                  DropdownMenuItem(
                    value: DistanceUnit.feet,
                    child: Text('Pies (ft)'),
                  ),
                ],
              ),
            ),
            ListTile(
              title: const Text('Unidad Angular'),
              subtitle: const Text('Selecciona grados o radianes'),
              trailing: DropdownButton<AngleUnit>(
                value: bloc.settings.angleUnit,
                onChanged: (AngleUnit? newValue) {
                  if (newValue != null) {
                    bloc.updateSettings(
                      bloc.settings.copyWith(angleUnit: newValue),
                    );
                  }
                },
                items: const [
                  DropdownMenuItem(
                    value: AngleUnit.degrees,
                    child: Text('Grados (°)'),
                  ),
                  DropdownMenuItem(
                    value: AngleUnit.radians,
                    child: Text('Radianes (rad)'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensitivitySection(AppStateBloc bloc) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sensibilidad y Umbrales',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text('Umbral de Cambio: ${bloc.settings.changeThreshold.toStringAsFixed(1)}°'),
              subtitle: Slider(
                value: bloc.settings.changeThreshold,
                min: 0.1,
                max: 2.0,
                divisions: 19,
                label: bloc.settings.changeThreshold.toStringAsFixed(1),
                onChanged: (double value) {
                  bloc.updateSettings(
                    bloc.settings.copyWith(changeThreshold: value),
                  );
                },
              ),
            ),
            ListTile(
              title: Text('Tiempo de Estabilidad: ${bloc.settings.stabilityTime}s'),
              subtitle: Slider(
                value: bloc.settings.stabilityTime.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                label: '${bloc.settings.stabilityTime}s',
                onChanged: (double value) {
                  bloc.updateSettings(
                    bloc.settings.copyWith(stabilityTime: value.toInt()),
                  );
                },
              ),
            ),
            const ListTile(
              title: Text('Explicación:'),
              subtitle: Text('Umbral más bajo = mayor sensibilidad a cambios\nTiempo mayor = menos notificaciones de estabilidad'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppearanceSection(AppStateBloc bloc) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apariencia y Sonido',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Voz de Notificación (TTS)'),
              subtitle: const Text('Anuncios por voz para alertas importantes'),
              value: bloc.settings.soundEnabled,
              onChanged: (bool value) {
                bloc.updateSettings(
                  bloc.settings.copyWith(soundEnabled: value),
                );
              },
            ),
            ListTile(
              title: const Text('Tema de la Aplicación'),
              subtitle: const Text('Selecciona tema claro u oscuro'),
              trailing: DropdownButton<ThemeMode>(
                value: bloc.settings.themeMode,
                onChanged: (ThemeMode? newValue) {
                  if (newValue != null) {
                    bloc.updateSettings(
                      bloc.settings.copyWith(themeMode: newValue),
                    );
                  }
                },
                items: const [
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text('Claro'),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text('Oscuro'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acerca de',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Versión'),
              subtitle: const Text('1.0.0'),
            ),
            ListTile(
              leading: const Icon(Icons.engineering),
              title: const Text('Dispositivo'),
              subtitle: const Text('ESP32 - Cinta Métricatrónica'),
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('Desarrollado con Flutter'),
              subtitle: const Text('Sistema Mecatrónico'),
            ),
          ],
        ),
      ),
    );
  }

  void _scanDevices(AppStateBloc bloc) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Buscando dispositivos ESP32...')),
      );
      bloc.scanForDevices();
    }
  }

  void _showAvailableDevices(AppStateBloc bloc) {
    showDialog(
      context: context,
      builder: (context) => DevicesDialog(bloc: bloc),
    );
  }
}

class DevicesDialog extends StatefulWidget {
  final AppStateBloc bloc;

  const DevicesDialog({super.key, required this.bloc});

  @override
  State<DevicesDialog> createState() => _DevicesDialogState();
}

class _DevicesDialogState extends State<DevicesDialog> {
  List<DiscoveredDevice> _devices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAvailableDevices();
  }

  Future<void> _loadAvailableDevices() async {
    try {
      // Obtener dispositivos ya escaneados
      _devices = widget.bloc.availableDevices;
      
      // Si no hay dispositivos, iniciar nuevo escaneo
      if (_devices.isEmpty) {
        widget.bloc.scanForDevices();
        
        // Esperar un poco y actualizar
        await Future.delayed(const Duration(seconds: 3));
        _devices = widget.bloc.availableDevices;
      }
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando dispositivos: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Dispositivos BLE Disponibles'),
      content: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _devices.isEmpty
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bluetooth_disabled, size: 50, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No se encontraron dispositivos ESP32'),
                    SizedBox(height: 8),
                    Text('Asegúrate de que el dispositivo esté encendido y en modo descubrible'),
                  ],
                )
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _devices.length,
                    itemBuilder: (context, index) {
                      final device = _devices[index];
                      return ListTile(
                        leading: const Icon(Icons.bluetooth),
                        title: Text(device.name.isEmpty ? 'Dispositivo Desconocido' : device.name),
                        subtitle: Text('ID: ${device.id.substring(0, 12)}...'),
                        trailing: widget.bloc.connectedDevice?.address == device.id
                            ? const Icon(Icons.check, color: Colors.green)
                            : null,
                        onTap: () {
                          widget.bloc.connectToDevice(device);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
                ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
        TextButton(
          onPressed: _loadAvailableDevices,
          child: const Text('Actualizar'),
        ),
      ],
    );
  }
}