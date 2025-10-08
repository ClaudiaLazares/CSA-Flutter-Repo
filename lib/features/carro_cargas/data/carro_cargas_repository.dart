import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/http_client.dart';
import '../../../core/network/decoded_response.dart';
import '../../../core/utils/api_utils.dart';
import '../models/carro_carga_request.dart';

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
}
