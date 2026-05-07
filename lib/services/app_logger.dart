/// Logger centralizado para la aplicación
/// Proporciona métodos para registrar información, advertencias y errores
class AppLogger {
  static const String _prefix = '[GastosApp]';

  /// Log de información general
  static void info(String message) {
    print('$_prefix [INFO] $message');
  }

  /// Log de depuración
  static void debug(String message) {
    print('$_prefix [DEBUG] $message');
  }

  /// Log de advertencias
  static void warning(String message) {
    print('$_prefix [WARNING] $message');
  }

  /// Log de errores con stack trace opcional
  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    print('$_prefix [ERROR] $message');
    if (error != null) {
      print('Error: $error');
    }
    if (stackTrace != null) {
      print('Stack trace:\n$stackTrace');
    }
  }

  /// Log de operaciones completadas
  static void success(String message) {
    print('$_prefix [SUCCESS] ✓ $message');
  }
}
