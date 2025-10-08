import 'dart:io';
import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/http_client.dart';
import '../../../core/network/decoded_response.dart';
import '../../../core/utils/api_utils.dart';
import 'package:http_parser/http_parser.dart';
import '../models/tipo_evidencia_model.dart';


class CombustibleRepository {
  late final HttpClient _http;

  CombustibleRepository({HttpClient? httpClient}) {
    _http = httpClient ?? HttpClient(baseUrl: ApiConfig.baseUrlPrueba);
  }

  Future<ApiResponse<List<TipoEvidenciaModel>>> getTipoEvidencias() async {
    final DecodedResponse res = await _http.getJson(LogisticaEndpoints.tipoEvidencia);
    final status = res.statusCode;
    final body = res.body;

    if (status == 200 || status == 400) {
      final isError = ApiUtils.backendIsError(body);
      final message = ApiUtils.friendlyMessage(body, status);

      if (isError) {
        return ApiResponse<List<TipoEvidenciaModel>>(isError: true, message: message, data: null);
      }

      final data = body?['data'];
      if (data is List) {
        final list = data
            .whereType<Map<String, dynamic>>()
            .map((m) => TipoEvidenciaModel.fromJson(m))
            .toList();
        return ApiResponse<List<TipoEvidenciaModel>>(isError: false, message: message, data: list);
      }

      return ApiResponse<List<TipoEvidenciaModel>>(
        isError: true,
        message: 'Formato de respuesta inesperado.',
        data: null,
      );
    }

    final msg = ApiUtils.friendlyMessage(body, status);
    return ApiResponse<List<TipoEvidenciaModel>>(isError: true, message: msg, data: null);
  }
  Future<ApiResponse<void>> uploadEvidenciaCombustible({
    required int usuarioId,
    required int vehiculoId,
    required int tipoEvidenciaId,
    required File photoFile,
    required String ubicacion, // "lat,lon"
    String? nombre,
  }) async {
    final DecodedResponse res = await _http.postMultipart(
      LogisticaEndpoints.carroArranque, // ya existe en ApiConfig
      fields: {
        'UsuarioID': usuarioId.toString(),
        'Ubicacion': ubicacion,
        'Id_Vehiculo': vehiculoId.toString(),
        'Id_Evidencia': tipoEvidenciaId.toString(),
      },
      files: [
        MultipartFileAttachment.file(
          field: 'file',
          file: photoFile,
          filename: photoFile.uri.pathSegments.last,
          contentType: MediaType('image', 'jpeg'), // ajusta si usas .png
        ),
      ],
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
}
