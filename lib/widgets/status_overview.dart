import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../blocs/app_state_bloc.dart';
import '../utils/formatters.dart';

class StatusOverviewWidget extends StatelessWidget {
  const StatusOverviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateBloc>(
      builder: (context, bloc, child) {
        return Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resumen de Estado',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildStatusRow('Estado General', _getStateText(bloc.currentState), 
                    _getStateColor(bloc.currentState)),
                if (bloc.connectedDevice != null) ...[
                  _buildStatusRow('Dispositivo', bloc.connectedDevice!.name, Colors.green),
                  _buildStatusRow('Dirección', bloc.connectedDevice!.address, Colors.grey),
                ],
                if (bloc.currentData != null) ...[
                  _buildStatusRow('Última Actualización', 
                      Formatters.formatTime(bloc.currentData!.timestamp), Colors.blue),
                  _buildStatusRow('Total Notificaciones', 
                      '${bloc.notifications.length}', Colors.purple),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 28),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: color.withValues(alpha: 76)),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStateText(AppState state) {
    switch (state) {
      case AppState.initializing:
        return 'Inicializando';
      case AppState.btConnecting:
        return 'Conectando BT';
      case AppState.connected:
        return 'Conectado';
      case AppState.measuring:
        return 'Midiendo';
      case AppState.error:
        return 'Error';
    }
  }

  Color _getStateColor(AppState state) {
    switch (state) {
      case AppState.initializing:
        return Colors.orange;
      case AppState.btConnecting:
        return Colors.blue;
      case AppState.connected:
        return Colors.green;
      case AppState.measuring:
        return Colors.green;
      case AppState.error:
        return Colors.red;
    }
  }
}