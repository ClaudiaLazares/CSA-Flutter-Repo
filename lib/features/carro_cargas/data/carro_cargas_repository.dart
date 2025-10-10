import 'dart:typed_data';
import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/http_client.dart';
import '../../../core/network/decoded_response.dart';
import '../../../core/utils/api_utils.dart';
import '../models/carro_carga_request.dart';
import '../models/evidencia_item_model.dart';
import '../../../core/network/decoded_bytes_response.dart';
class CarroCargasRepository {
  late final HttpClient _http;

  CarroCargasRepository({HttpClient? httpClient}) {
    _http = httpClient ?? HttpClient(baseUrl: ApiConfig.baseUrlPrueba);
  }

  Future<ApiResponse<void>> registrarCarga(CarroCargaRequest req) async {
    final DecodedResponse res = await _http.postJson(
      LogisticaEndpoints.carroCargas,
      body: req.toJson(),
    );

    final status = res.statusCode;
    final body = res.body;

    if (status == 200 || status == 400) {
      final isError = ApiUtils.backendIsError(body);
      final message = ApiUtils.friendlyMessage(body, status);
      return ApiResponse<void>(isError: isError, message: message, data: null);
    }

    final msg = ApiUtils.friendlyMessage(body, status);
    return ApiResponse<void>(isError: true, message: msg, data: null);
  }
  Future<ApiResponse<List<EvidenciaItemModel>>> listarEvidenciasFecha({
    required int idVehiculo
  }) async {
    final query = <String, String>{
      'idVehiculo': idVehiculo.toString(),
    };

    final DecodedResponse res =
    await _http.getJson(LogisticaEndpoints.carroEvidenciaFecha, query: query);
    final status = res.statusCode;
    final body = res.body;

    if (status == 200 || status == 400) {
      final isError = ApiUtils.backendIsError(body);
      final message = ApiUtils.friendlyMessage(body, status);
      if (isError) {
        return ApiResponse<List<EvidenciaItemModel>>(isError: true, message: message, data: null);
      }
      final data = body?['data'];
      if (data is List) {
        final list = data
            .whereType<Map<String, dynamic>>()
            .map((m) => EvidenciaItemModel.fromJson(m))
            .toList();
        return ApiResponse<List<EvidenciaItemModel>>(isError: false, message: message, data: list);
      }
      // data vacío o no lista => regresa vacío sin error
      return ApiResponse<List<EvidenciaItemModel>>(isError: false, message: message, data: <EvidenciaItemModel>[]);
    }

    final msg = ApiUtils.friendlyMessage(body, status);
    return ApiResponse<List<EvidenciaItemModel>>(isError: true, message: msg, data: null);
  }

  Future<ApiResponse<Uint8List>> descargarEvidenciaFoto({
    required String rutaArchivo,
  }) async {
    final DecodedBytesResponse res = await _http.getBytesSafe(
      LogisticaEndpoints.carroEvidenciaFoto,
      query: {'nombreArchivo': rutaArchivo},
    );

    // Si viene JSON (error 400), bodyJson no es null
    if (res.bodyJson != null) {
      final status = res.statusCode;
      final isError = ApiUtils.backendIsError(res.bodyJson);
      final message = ApiUtils.friendlyMessage(res.bodyJson, status);
      return ApiResponse<Uint8List>(isError: isError, message: message, data: null);
    }

    // Si llega binario (OK 200), revisa content-type por si quieres validar
    if (res.statusCode == 200 && res.bytes != null) {
      return ApiResponse<Uint8List>(isError: false, message: 'Ok', data: res.bytes);
    }

    // Otros códigos
    final msg = ApiUtils.friendlyMessage(res.bodyJson, res.statusCode);
    return ApiResponse<Uint8List>(isError: true, message: msg, data: null);
  }
}
