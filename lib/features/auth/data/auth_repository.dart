import '../../../core/models/api_response.dart';
import '../../../core/network/http_client.dart';
import '../../../core/network/decoded_response.dart';
import '../../../core/config/api_config.dart';
import '../../../core/utils/api_utils.dart';
import '../models/user_model.dart';

class AuthRepository {
  late final HttpClient _http;

  AuthRepository({HttpClient? httpClient}) {
    _http = httpClient ?? HttpClient(baseUrl: ApiConfig.baseUrlPrueba);
  }

  Future<ApiResponse<UserModel>> login({
    required String login,
    required String pass,
  }) async {
    final DecodedResponse res = await _http.getJson(
      AuthEndpoints.login,
      query: {'login': login, 'pass': pass},
    );

    final body = res.body;
    final status = res.statusCode;

    if (status == 200 || status == 400) {
      // En ambos casos el backend puede mandar {isError, message, data}
      final isError = ApiUtils.backendIsError(body);
      final message = ApiUtils.friendlyMessage(body, status);

      if (isError) {
        return ApiResponse<UserModel>(isError: true, message: message, data: null);
      }

      // Éxito: data como objeto
      final dataJson = body?['data'];
      if (dataJson is Map<String, dynamic>) {
        final user = UserModel.fromJson(dataJson);
        return ApiResponse<UserModel>(isError: false, message: message, data: user);
      } else {
        return ApiResponse<UserModel>(
          isError: true,
          message: 'Formato de respuesta inesperado.',
          data: null,
        );
      }
    }

    // Otros códigos: error de transporte o servidor
    final msg = ApiUtils.friendlyMessage(body, status);
    return ApiResponse<UserModel>(isError: true, message: msg, data: null);
  }
}
