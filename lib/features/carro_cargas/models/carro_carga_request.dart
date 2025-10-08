class CarroCargaRequest {
  final int idUsuario;     // Id_Usuario
  final int km;            // Km
  final int litros;        // Litros
  final double precioLitro; // PrecioLitro (float)
  final int idVehiculo;    // Id_Vehiculo

  CarroCargaRequest({
    required this.idUsuario,
    required this.km,
    required this.litros,
    required this.precioLitro,
    required this.idVehiculo,
  });

  Map<String, dynamic> toJson() => {
    'Id_Usuario': idUsuario,
    'Km': km,
    'Litros': litros,
    'PrecioLitro': precioLitro, // double/float
    'Id_Vehiculo': idVehiculo,
  };
}
