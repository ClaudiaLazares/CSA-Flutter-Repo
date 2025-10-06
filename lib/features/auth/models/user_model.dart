class UserModel {
  final List<int> idVehiculo; // array
  final int idSucursal;
  final int idAgencia;
  final int idUsuario;

  UserModel({
    required this.idVehiculo,
    required this.idSucursal,
    required this.idAgencia,
    required this.idUsuario,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // json aquí es el objeto dentro de "data"
    final list = (json['Id_Vehiculo'] as List?) ?? const [];
    return UserModel(
      idVehiculo: list.map((e) => (e as num).toInt()).toList(),
      idSucursal: (json['Id_Sucursal'] as num).toInt(),
      idAgencia: (json['Id_Agencia'] as num).toInt(),
      idUsuario: (json['Id_Usuario'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'Id_Vehiculo': idVehiculo,
    'Id_Sucursal': idSucursal,
    'Id_Agencia': idAgencia,
    'Id_Usuario': idUsuario,
  };
}
