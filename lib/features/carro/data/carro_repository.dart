import '/core/config/api_config.dart';
import '/core/models/api_response.dart';
import '/core/utils/api_utils.dart';
import '/core/network/http_client.dart';
import '/features/carro/models/carro_model.dart';
import '../../../core/network/decoded_response.dart';

class CarroRepository {
  final HttpClient _http;

  CarroRepository({required HttpClient httpClient}) : _http = httpClient;

  Future<ApiResponse<List<CarroModel>>> getVehiculos(int idUsuario) async {

    // Realizamos la petición GET con el 'id' del usuario
    final DecodedResponse res = await _http.getJson(
      LogisticaEndpoints.carroInicio,
      query: {'id': idUsuario.toString()},
    );

    final body = res.body;
    final status = res.statusCode;

    // Tu backend devuelve 200 en éxito y error
    if (status == 200) {
      final isError = ApiUtils.backendIsError(body);
      final message = ApiUtils.friendlyMessage(body, status);

      if (isError) {
        return ApiResponse(isError: true, message: message, data: null);
      }

      // Éxito: 'data' es una LISTA de objetos
      final dataList = body?['data'] as List?;
      if (dataList != null) {

        // Mapeamos la lista de JSON a lista de CarroModel
        final carros = dataList
            .map((item) => CarroModel.fromJson(item as Map<String, dynamic>))
            .toList();

        return ApiResponse(isError: false, message: message, data: carros);
      } else {
        return ApiResponse(
          isError: true,
          message: 'Formato de respuesta inesperado.',
          data: null,
        );
      }
    }

    final msg = ApiUtils.friendlyMessage(body, status);
    return ApiResponse(isError: true, message: msg, data: null);
  }
}