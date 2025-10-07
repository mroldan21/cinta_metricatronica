class MeasurementData {
  final double lateralLevel;
  final double frontalLevel;
  final double distance;
  final DateTime timestamp;
  final bool isStable;

  MeasurementData({
    required this.lateralLevel,
    required this.frontalLevel,
    required this.distance,
    required this.timestamp,
    this.isStable = false,
  });

  factory MeasurementData.fromString(String data) {
    try {
      final parts = data.split(',');
      double lateral = 0.0;
      double frontal = 0.0;
      double dist = 0.0;

      for (String part in parts) {
        final keyValue = part.split(':');
        if (keyValue.length == 2) {
          switch (keyValue[0].trim()) {
            case 'L':
              lateral = double.tryParse(keyValue[1].trim()) ?? 0.0;
              break;
            case 'N':
              frontal = double.tryParse(keyValue[1].trim()) ?? 0.0;
              break;
            case 'D':
              dist = double.tryParse(keyValue[1].trim()) ?? 0.0;
              break;
          }
        }
      }

      return MeasurementData(
        lateralLevel: lateral,
        frontalLevel: frontal,
        distance: dist,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      throw FormatException('Error parsing measurement data: $e');
    }
  }

  @override
  String toString() {
    return 'Lateral: $lateralLevel°, Frontal: $frontalLevel°, Distance: $distance m';
  }

  MeasurementData copyWith({
    double? lateralLevel,
    double? frontalLevel,
    double? distance,
    DateTime? timestamp,
    bool? isStable,
  }) {
    return MeasurementData(
      lateralLevel: lateralLevel ?? this.lateralLevel,
      frontalLevel: frontalLevel ?? this.frontalLevel,
      distance: distance ?? this.distance,
      timestamp: timestamp ?? this.timestamp,
      isStable: isStable ?? this.isStable,
    );
  }
}