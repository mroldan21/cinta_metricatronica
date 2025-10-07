import 'package:flutter/material.dart';

class ConnectionStatusWidget extends StatelessWidget {
  final bool isConnected;
  final String deviceName;
  final VoidCallback onReconnect;

  const ConnectionStatusWidget({
    super.key,
    required this.isConnected,
    required this.deviceName,
    required this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // LED indicador
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isConnected ? Colors.green : Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: isConnected ? Colors.green.withValues(alpha: 128) : Colors.red.withValues(alpha: 128),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Texto de estado
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isConnected ? 'Conectado' : 'Desconectado',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isConnected ? Colors.green : Colors.red,
                    ),
                  ),
                  Text(
                    deviceName,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            
            // Botón de acción
            if (!isConnected)
              ElevatedButton(
                onPressed: onReconnect,
                child: const Text('Reconectar'),
              ),
          ],
        ),
      ),
    );
  }
}