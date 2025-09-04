
/// Helper para mostrar texto tanto de String como Map
String displayText(dynamic val) {
  if (val is String) return val;
  if (val is Map<String, dynamic>) {
    return val["label"] ?? val["value"]?.toString() ?? "???";
  }
  return val.toString();
}
