import 'package:flutter/material.dart';
import '../services/smart_notifier.dart';

class SmartNotificationWidget extends StatelessWidget {
  final List<SmartNotification> notifications;

  const SmartNotificationWidget({
    super.key,
    required this.notifications,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Notificaciones',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            
            const SizedBox(height: 10),
            
            Expanded(
              child: notifications.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay notificaciones',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      reverse: true,
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final notification = notifications[index];
                        return _buildNotificationItem(notification);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(SmartNotification notification) {
    Color backgroundColor;
    IconData icon;
    
    switch (notification.type) {
      case NotificationType.stable:
        backgroundColor = Colors.green.withValues(alpha: 28);
        icon = Icons.check_circle;
        break;
      case NotificationType.changing:
        backgroundColor = Colors.orange.withValues(alpha: 28);
        icon = Icons.trending_up;
        break;
      case NotificationType.critical:
        backgroundColor = Colors.red.withValues(alpha: 28);
        icon = Icons.warning;
        break;
      case NotificationType.connection:
        backgroundColor = Colors.blue.withValues(alpha: 28);
        icon = Icons.bluetooth;
        break;
      case NotificationType.device:
        backgroundColor = Colors.purple.withValues(alpha: 28);
        icon = Icons.device_hub;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: backgroundColor.withValues(alpha: 28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: _getIconColor(notification.type)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.message,
                  style: TextStyle(
                    fontSize: 12,
                    color: _getTextColor(notification.type),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(notification.timestamp),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getIconColor(NotificationType type) {
    switch (type) {
      case NotificationType.stable: return Colors.green;
      case NotificationType.changing: return Colors.orange;
      case NotificationType.critical: return Colors.red;
      case NotificationType.connection: return Colors.blue;
      case NotificationType.device: return Colors.purple;
    }
  }

  Color _getTextColor(NotificationType type) {
    switch (type) {
      case NotificationType.stable: return Colors.green.shade800;
      case NotificationType.changing: return Colors.orange.shade800;
      case NotificationType.critical: return Colors.red.shade800;
      case NotificationType.connection: return Colors.blue.shade800;
      case NotificationType.device: return Colors.purple.shade800;
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inSeconds < 60) {
      return 'Hace ${difference.inSeconds}s';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes}m';
    } else {
      return 'Hace ${difference.inHours}h';
    }
  }
}