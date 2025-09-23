import '../../../core/models/api_response.dart';
import '../../../core/network/http_client.dart';
import '../../../core/config/api_config.dart';
import '../models/user_model.dart';


class AuthRepository {
  late final HttpClient _http;
  AuthRepository({HttpClient? httpClient}) {
    _http = httpClient ?? HttpClient(baseUrl: ApiConfig.baseUrlPrueba);
  }


  Future<ApiResponse<UserModel>> login({required String usuario, required String password}) async {
    final json = await _http.getJson(
      AuthEndpoints.sesion,
      query: {'usuario': usuario, 'parametro': password},
    );
    return ApiResponse<UserModel>.fromJson(json, (obj) => UserModel.fromJson(obj as Map<String, dynamic>));
  }
}