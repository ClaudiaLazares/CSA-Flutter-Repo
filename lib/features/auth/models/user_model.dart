class UserModel {
  final int idUsuario;
  final String login;
  final String nombre;
  final String? puesto;
  final String? rol;
  final int idSucursal;
  final String? sucursal;
  final String? personal;
  final int idIntelisis;
  final String? correo;
  final String? departamento;
  final String? agente;
  final int? puestoId;
  final String? alias;
  final double? objetivo;


  UserModel({
    required this.idUsuario,
    required this.login,
    required this.nombre,
    this.puesto,
    this.rol,
    required this.idSucursal,
    this.sucursal,
    this.personal,
    required this.idIntelisis,
    this.correo,
    this.departamento,
    this.agente,
    this.puestoId,
    this.alias,
    this.objetivo,
  });


  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUsuario: json['Id_Usuario'] as int,
      login: json['Login'] as String,
      nombre: json['Nombre'] as String,
      puesto: json['Puesto'] as String?,
      rol: json['Rol'] as String?,
      idSucursal: json['Id_Sucursal'] as int,
      sucursal: json['Sucursal'] as String?,
      personal: json['Personal'] as String?,
      idIntelisis: (json['Id_Intelisis'] as num?)?.toInt() ?? 0,
      correo: json['Correo'] as String?,
      departamento: json['Departamento'] as String?,
      agente: json['Agente'] as String?,
      puestoId: json['PuestoID'] as int?,
      alias: json['Alias'] as String?,
      objetivo: (json['Objetivo'] as num?)?.toDouble(),
    );
  }


  Map<String, dynamic> toJson() => {
    'Id_Usuario': idUsuario,
    'Login': login,
    'Nombre': nombre,
    'Puesto': puesto,
    'Rol': rol,
    'Id_Sucursal': idSucursal,
    'Sucursal': sucursal,
    'Personal': personal,
    'Id_Intelisis': idIntelisis,
    'Correo': correo,
    'Departamento': departamento,
    'Agente': agente,
    'PuestoID': puestoId,
    'Alias': alias,
    'Objetivo': objetivo,
  };
}