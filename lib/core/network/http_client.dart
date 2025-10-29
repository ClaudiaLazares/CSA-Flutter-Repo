import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'decoded_response.dart';
import 'dart:typed_data';
import 'decoded_bytes_response.dart';

class HttpClient {
  final String baseUrl;
  final http.Client _client;

  HttpClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();
  Future<DecodedBytesResponse> getBytesSafe(
      String path, {
        Map<String, String>? query,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(baseUrl + path).replace(queryParameters: query);
    try {
      final res = await _client.get(uri, headers: {
        'Accept': '*/*',
        if (headers != null) ...headers,
      });

      // Si el backend responde JSON (p.ej. 400), intenta decodificar para obtener message
      Map<String, dynamic>? bodyJson;
      Uint8List? bytes;
      try {
        bodyJson = _tryDecodeJson(res.body);
      } catch (_) {
        // no JSON => tomamos bytes crudos
      }
      if (bodyJson == null) {
        bytes = res.bodyBytes;
      }

      return DecodedBytesResponse(
        statusCode: res.statusCode,
        bytes: bytes,
        headers: res.headers.map((k, v) => MapEntry(k.toLowerCase(), v)),
        bodyJson: bodyJson,
      );
    } on SocketException catch (e) {
      return DecodedBytesResponse(
        statusCode: 0,
        bytes: null,
        headers: const {},
        bodyJson: {'message': e.message},
      );
    } catch (e) {
      return DecodedBytesResponse(
        statusCode: 0,
        bytes: null,
        headers: const {},
        bodyJson: {'message': e.toString()},
      );
    }
  }
  Future<DecodedResponse> postJson(
      String path, {
        Map<String, String>? query,
        Map<String, String>? headers,
        required Map<String, dynamic> body,
      }) async {
    final uri = Uri.parse(baseUrl + path).replace(queryParameters: query);
    try {
      final res = await _client.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (headers != null) ...headers,
        },
        body: json.encode(body),
      );
      return DecodedResponse(
        statusCode: res.statusCode,
        body: _tryDecodeJson(res.body),
      );
    } on SocketException catch (e) {
      return DecodedResponse(statusCode: 0, body: {'message': e.message});
    } catch (e) {
      return DecodedResponse(statusCode: 0, body: {'message': e.toString()});
    }
  }
  /// GET que **no lanza** por 4xx/5xx. Devuelve status + body (si es JSON).
  Future<DecodedResponse> getJson(
      String path, {
        Map<String, String>? query,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(baseUrl + path).replace(queryParameters: query);
    try {
      final res = await _client.get(uri, headers: {
        'Accept': 'application/json',
        if (headers != null) ...headers,
      });
      return DecodedResponse(
        statusCode: res.statusCode,
        body: _tryDecodeJson(res.body),
      );
    } on SocketException catch (e) {
      // Red caída / DNS / etc. status 0 y sin body
      return DecodedResponse(statusCode: 0, body: {'message': e.message});
    } catch (e) {
      return DecodedResponse(statusCode: 0, body: {'message': e.toString()});
    }
  }

  /// POST multipart que **no lanza** por 4xx/5xx.
  Future<DecodedResponse> postMultipart(
      String path, {
        Map<String, String>? fields,
        List<MultipartFileAttachment>? files,
        Map<String, String>? query,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(baseUrl + path).replace(queryParameters: query);
    try {
      final req = http.MultipartRequest('POST', uri);
      if (headers != null && headers.isNotEmpty) req.headers.addAll(headers);
      if (fields != null) req.fields.addAll(fields);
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
            // Si llega aquí, tienes un adjunto inválido
            return DecodedResponse(
              statusCode: 0,
              body: {'message': 'Archivo inválido (sin bytes ni file)'},
            );
          }
        }
      }
      final streamed = await _client.send(req);
      final res = await http.Response.fromStream(streamed);
      return DecodedResponse(
        statusCode: res.statusCode,
        body: _tryDecodeJson(res.body),
      );
    } on SocketException catch (e) {
      return DecodedResponse(statusCode: 0, body: {'message': e.message});
    } catch (e) {
      return DecodedResponse(statusCode: 0, body: {'message': e.toString()});
    }
  }

  Map<String, dynamic>? _tryDecodeJson(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      // Si el backend devuelve array u otra cosa, lo envolvemos
      return {'data': decoded};
    } catch (_) {
      return null; // no es JSON
    }
  }
}

/// Adjuntos para multipart (público)
class MultipartFileAttachment {
  final String field;
  final File? file;
  final List<int>? bytes;
  final String? filename;
  final MediaType? contentType;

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
