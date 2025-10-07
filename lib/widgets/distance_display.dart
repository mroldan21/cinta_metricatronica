import 'package:flutter/material.dart';
import '../models/device_info.dart';

class DistanceDisplayWidget extends StatelessWidget {
  final double distance;
  final DistanceUnit unit;

  const DistanceDisplayWidget({
    super.key,
    required this.distance,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final displayDistance = unit == DistanceUnit.meters ? distance : distance * 3.28084;
    final unitText = unit == DistanceUnit.meters ? 'm' : 'ft';

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              'Distancia',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 10),
            
            Text(
              displayDistance.toStringAsFixed(2),
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            
            Text(
              unitText,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}