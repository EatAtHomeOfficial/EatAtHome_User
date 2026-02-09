/// Safely read a value from JSON and handle type mismatches.
/// Prints debug info if something goes wrong.
///
/// Example:
///   int id = safeParse<int>(json, 'id', defaultValue: 0);
///   String name = safeParse<String>(json, 'name', defaultValue: '');
T safeParse<T>(Map<String, dynamic> json, String key, {required T defaultValue}) {
  try {
    final value = json[key];

    if (value == null) return defaultValue;

    // If expecting String
    if (T == String) {
      return value.toString() as T;
    }

    // If expecting int
    if (T == int) {
      if (value is int) return value as T;
      if (value is String) return int.tryParse(value) as T? ?? defaultValue;
    }

    // If expecting double
    if (T == double) {
      if (value is double) return value as T;
      if (value is int) return (value.toDouble()) as T;
      if (value is String) return double.tryParse(value) as T? ?? defaultValue;
    }

    // If expecting bool
    if (T == bool) {
      if (value is bool) return value as T;
      if (value is String) {
        return (value.toLowerCase() == 'true' || value == '1') as T;
      }
      if (value is int) {
        return (value == 1) as T;
      }
    }

    return value as T;
  } catch (e) {
    print("⚠️ Error parsing key '$key' in JSON: ${json[key]} → Expected $T");
    print("Details: $e");
    return defaultValue;
  }
}
