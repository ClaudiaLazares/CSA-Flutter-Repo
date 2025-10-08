class TipoEvidenciaModel {
  final int id;
  final String nombre;

  TipoEvidenciaModel({required this.id, required this.nombre});

  factory TipoEvidenciaModel.fromJson(Map<String, dynamic> json) {
    return TipoEvidenciaModel(
      id: (json['Id'] as num).toInt(),
      nombre: json['Nombre'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'Id': id,
    'Nombre': nombre,
  };
}
