class ApiResponse<T> {
  final bool isError;
  final String? message;
  final T? data; // T suele ser UserModel en el login


  ApiResponse({required this.isError, this.message, this.data});


  factory ApiResponse.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic json) parseData,
      ) {
    final isError = json['isError'] == true;
    final message = json['message'] as String?;


    T? parsed;
    if (!isError) {
      final raw = json['data'];
// El API devuelve un array con un único usuario; tomamos el primero.
      if (raw is List && raw.isNotEmpty) {
        parsed = parseData(raw.first);
      }
    }


    return ApiResponse<T>(isError: isError, message: message, data: parsed);
  }
}