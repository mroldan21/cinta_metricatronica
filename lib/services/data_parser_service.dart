import 'dart:async';
import '../models/measurement_data.dart';
import 'package:flutter/foundation.dart';

class DataParserService {
  final StreamController<MeasurementData> _dataController = StreamController.broadcast();
  final StringBuffer _buffer = StringBuffer();
  
  Stream<MeasurementData> get dataStream => _dataController.stream;

  void processIncomingData(String rawData) {
    _buffer.write(rawData);
    String bufferContent = _buffer.toString();
    
    List<String> lines = bufferContent.split('\n');
    
    // Procesar líneas completas, dejar la incompleta en el buffer
    for (int i = 0; i < lines.length - 1; i++) {
      _processLine(lines[i].trim());
    }
    
    // Mantener la última línea incompleta en el buffer
    _buffer.clear();
    if (lines.isNotEmpty && !bufferContent.endsWith('\n')) {
      _buffer.write(lines.last);
    }
  }

  void _processLine(String line) {
    if (line.isEmpty) return;
    
    try {
      final measurement = MeasurementData.fromString(line);
      _dataController.add(measurement);
    } catch (e) {
      debugPrint('Error parsing line: $line - Error: $e');
    }
  }

  void dispose() {
    _dataController.close();
  }
}