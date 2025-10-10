import 'dart:typed_data';

class DecodedBytesResponse {
  final int statusCode;
  final Uint8List? bytes;
  final Map<String, String> headers;
  final Map<String, dynamic>? bodyJson; // si el servidor devuelve JSON (p.ej. error 400)
  DecodedBytesResponse({
    required this.statusCode,
    required this.bytes,
    required this.headers,
    this.bodyJson,
  });
}
