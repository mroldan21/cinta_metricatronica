import 'package:flutter/material.dart';

class LevelIndicatorWidget extends StatelessWidget {
  final double level;
  final String label;
  final bool isStable;

  const LevelIndicatorWidget({
    super.key,
    required this.level,
    required this.label,
    required this.isStable,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            
            const SizedBox(height: 10),
            
            // Indicador visual tipo bubble level
            Container(
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                children: [
                  // Líneas de referencia
                  Center(
                    child: Container(
                      height: 1,
                      color: Colors.grey.shade400,
                    ),
                  ),
                  
                  // Bubble
                  Positioned(
                    left: 50 + (level * 10), // Escala aproximada
                    top: 40,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _getBubbleColor(level),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _getBubbleColor(level).withValues(alpha: 128),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 10),
            
            // Valor numérico
            Text(
              '${level.toStringAsFixed(1)}°',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _getTextColor(level),
              ),
            ),
            
            // Indicador de estabilidad
            if (isStable)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Estable',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _getBubbleColor(double level) {
    double absLevel = level.abs();
    if (absLevel < 1.0) return Colors.green;
    if (absLevel < 5.0) return Colors.orange;
    return Colors.red;
  }

  Color _getTextColor(double level) {
    double absLevel = level.abs();
    if (absLevel < 1.0) return Colors.green;
    if (absLevel < 5.0) return Colors.orange;
    return Colors.red;
  }
}