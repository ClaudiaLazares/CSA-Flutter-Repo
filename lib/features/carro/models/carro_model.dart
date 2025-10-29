class CarroModel {
  final int idVehiculo;
  final String vehiculo;
  final String? fotoBase64; // La foto puede ser nula

  CarroModel({
    required this.idVehiculo,
    required this.vehiculo,
    this.fotoBase64,
  });

  // Factory para crear una instancia desde el JSON de la API
  factory CarroModel.fromJson(Map<String, dynamic> json) {
    return CarroModel(
      idVehiculo: (json['Id_Vehiculo'] as num).toInt(),
      vehiculo: json['Vehiculo'] as String,
      fotoBase64: json['Foto_Perfil_Base64'] as String?,
    );
  }
}