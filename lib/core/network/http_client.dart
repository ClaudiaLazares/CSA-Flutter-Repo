import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
/// Pequeño wrapper de http con helpers JSON y multipart.
class HttpClient {
  final String baseUrl;
  final http.Client _client;

  HttpClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  Future<Map<String, dynamic>> getJson(
      String path, {
        Map<String, String>? query,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(baseUrl + path).replace(queryParameters: query);
    final res = await _client.get(uri, headers: {
      'Accept': 'application/json',
      if (headers != null) ...headers,
    });
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    }
    throw HttpException('GET ${uri.toString()} → ${res.statusCode}: ${res.body}');
  }

  /// POST multipart/form-data.
  /// - [fields]: campos simples del formulario
  /// - [files]: lista de archivos a subir
  /// - [query]: parámetros de query string opcionales
  Future<Map<String, dynamic>> postMultipart(
      String path, {
        Map<String, String>? fields,
        List<MultipartFileAttachment>? files,
        Map<String, String>? query,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(baseUrl + path).replace(queryParameters: query);
    final req = http.MultipartRequest('POST', uri);

    // Headers extra (no pongas Content-Type aquí; MultipartRequest lo fija).
    if (headers != null && headers.isNotEmpty) {
      req.headers.addAll(headers);
    }

    // Campos
    if (fields != null) {
      req.fields.addAll(fields);
    }

    // Archivos
    if (files != null) {
      for (final f in files) {
        if (f.bytes != null) {
          req.files.add(http.MultipartFile.fromBytes(
            f.field,
            f.bytes!,
            filename: f.filename ?? 'upload.bin',
            contentType: f.contentType,
          ));
        } else if (f.file != null) {
          req.files.add(await http.MultipartFile.fromPath(
            f.field,
            f.file!.path,
            filename: f.filename,
            contentType: f.contentType,
          ));
        } else {
          throw ArgumentError('MultipartFileAttachment sin bytes ni file');
        }
      }
    }

    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    }

    // Propaga el body para que puedas leer message del 400.
    throw HttpException('POST ${uri.toString()} → ${res.statusCode}: ${res.body}');
  }
}

/// Clase PÚBLICA para adjuntar archivos en multipart.
/// Usa [file] (de sistema) o [bytes] (en memoria). Uno de los dos debe existir.
class MultipartFileAttachment {
  final String field;
  final File? file;
  final List<int>? bytes;
  final String? filename;
  final MediaType? contentType; // Opcional

  MultipartFileAttachment.file({
    required this.field,
    required File this.file,
    this.filename,
    this.contentType,
  }) : bytes = null;

  MultipartFileAttachment.bytes({
    required this.field,
    required List<int> this.bytes,
    this.filename,
    this.contentType,
  }) : file = null;
}