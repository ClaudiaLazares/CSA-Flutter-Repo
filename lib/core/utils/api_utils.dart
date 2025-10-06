class ApiUtils {
  /// Extrae 'message' del body del backend (si existe), con fallback genérico
  static String friendlyMessage(Map<String, dynamic>? body, int statusCode) {
    if (body != null) {
      final msg = body['message'];
      if (msg is String && msg.trim().isNotEmpty) return msg;
    }
    if (statusCode == 0) return 'Sin conexión a la red.';
    if (statusCode >= 500) return 'Servidor no disponible. Intenta más tarde.';
    if (statusCode == 400) return 'Solicitud inválida.';
    return 'Error inesperado. ($statusCode)';
  }

  /// Devuelve true si la respuesta del backend indica isError.
  static bool backendIsError(Map<String, dynamic>? body) {
    final v = body?['isError'];
    return v == true; // acepta null como false
  }
}
