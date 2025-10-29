// En core/config/service_locator.dart
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart' as http_io;
import 'dart:io' as io;

//CARRO_CARGAS
import '../../features/carro_cargas/data/carro_cargas_repository.dart';
//CARRO_COMBUSTIBLE
import '../../features/carro_combustible/data/combustible_repository.dart';
import '/core/network/http_client.dart'; // Ajusta la ruta
import '/core/config/api_config.dart';   // Ajusta la ruta
//AUTH
import '/features/auth/data/auth_repository.dart'; // Ajusta la ruta
//CARRO INICIO
import '/features/carro/data/carro_repository.dart';
final locator = GetIt.instance;

void setupLocator() {
  const allowedHost = '187.210.65.46';

  final ioHttp = io.HttpClient()
    ..badCertificateCallback = (io.X509Certificate cert, String host, int port) {
      return host == allowedHost;
    };
  final baseClient = http_io.IOClient(ioHttp);
  // 3. Registrar tu wrapper HttpClient (el que tiene getJson)
  //    Le inyectamos el cliente configurado (baseClient)
  locator.registerLazySingleton<HttpClient>(() => HttpClient(
    baseUrl: ApiConfig.baseUrlProduccion,
    client: baseClient,
  ));
  //AUTH
  locator.registerLazySingleton<AuthRepository>(
        () => AuthRepository(
      httpClient: locator<HttpClient>(), // Inyecta el HttpClient configurado
    ),
  );
  //CARRO_COMBUSTIBLE
  locator.registerLazySingleton<CombustibleRepository>(
      ()=> CombustibleRepository(
        httpClient: locator<HttpClient>(),
      )
  );
  //CARRO_CARGAS
  locator.registerLazySingleton<CarroCargasRepository>(
      ()=>CarroCargasRepository(
        httpClient: locator<HttpClient>()
      )
  );
  //CARRO INICIO
  locator.registerLazySingleton<CarroRepository>(
        () => CarroRepository(httpClient: locator<HttpClient>()),
  );
}