class EvidenciaItemModel {
  final String nombre;
  final int arranqueId;
  final int idEvidencia;
  final String rutaArchivo;

  EvidenciaItemModel({
    required this.nombre,
    required this.arranqueId,
    required this.idEvidencia,
    required this.rutaArchivo,
  });

  factory EvidenciaItemModel.fromJson(Map<String, dynamic> json) {
    return EvidenciaItemModel(
      nombre: json['Nombre'] as String,
      arranqueId: (json['ArranqueID'] as num).toInt(),
      idEvidencia: (json['Id_Evidencia'] as num).toInt(),
      rutaArchivo: json['RutaArchivo'] as String,
    );
  }
}
