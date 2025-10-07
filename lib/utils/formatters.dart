import 'package:intl/intl.dart';
import '../models/device_info.dart';

class Formatters {
  static final DateFormat _timeFormat = DateFormat('HH:mm:ss');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
  
  static String formatTime(DateTime dateTime) {
    return _timeFormat.format(dateTime);
  }
  
  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }
  
  static String formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}s';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m';
    } else if (duration.inHours < 24) {
      return '${duration.inHours}h';
    } else {
      return '${duration.inDays}d';
    }
  }
  
  static String formatDistance(double distance, DistanceUnit unit) {
    final value = unit == DistanceUnit.meters ? distance : distance * 3.28084;
    final unitSymbol = unit == DistanceUnit.meters ? 'm' : 'ft';
    return '${value.toStringAsFixed(2)} $unitSymbol';
  }
  
  static String formatAngle(double angle, AngleUnit unit) {
    final value = unit == AngleUnit.degrees ? angle : angle * (180 / 3.14159);
    final unitSymbol = unit == AngleUnit.degrees ? '°' : 'rad';
    return '${value.toStringAsFixed(1)}$unitSymbol';
  }
  
  static String formatDeviceName(String name) {
    if (name.length > 20) {
      return '${name.substring(0, 17)}...';
    }
    return name;
  }
  
  static String formatMacAddress(String address) {
    if (address.length == 17) return address; // Ya formateado
    return address.toUpperCase().replaceAllMapped(
      RegExp(r'(.{2})(?!$)'),
      (Match m) => '${m[1]}:',
    );
  }
}