class ApiConfig {
// Cambia estas URLs según tu entorno/dispositivo
  static const baseUrlProduccion = 'http://192.168.137.1:53650'; // IIS Auth
  static const baseUrlPrueba = 'http://192.168.137.1:8080'; // Logística
}


class AuthEndpoints {
  static const sesion = '/api/ApiAsignarOT/Sesion';
  static const login = '/api/Logistica/Login';
}


class LogisticaEndpoints {
  static const carroArranque = '/api/Logistica/Evidencia/Carro/Arranque';
  static const tipoEvidencia = '/api/Logistica/Evidencia/Tipo';
  static const carroCargas = '/api/Logistica/Evidencia/Carro/Cargas';
  static const carroEvidenciaFecha = '/api/Logistica/Evidencia/Carro/Fecha';
  static const carroEvidenciaFoto = '/api/Logistica/Evidencia/Carro/Foto';
}