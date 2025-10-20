import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../core/config/service_locator.dart';
import '../../../core/storage/session_storage.dart';
import '../../auth/models/user_model.dart';
import '../data/carro_cargas_repository.dart';
import '../models/carro_carga_request.dart';
import '../models/evidencia_item_model.dart';
class CarroCargasPage extends StatefulWidget {
  final int idVehiculo;

  const CarroCargasPage({
    super.key,
    required this.idVehiculo,
  });

  @override
  State<CarroCargasPage> createState() => _CarroCargasPageState();
}

class _CarroCargasPageState extends State<CarroCargasPage> {
  final _formKey = GlobalKey<FormState>();
  final _kmCtrl = TextEditingController();
  final _litrosCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();

  final _repo = locator<CarroCargasRepository>();
  bool _sending = false;
  UserModel? _user;

  // Evidencias
  bool _loadingEvidencias = false;
  String? _errorEvidencias;
  List<EvidenciaItemModel> _evidencias = const [];
  bool _downloadingFoto = false;
  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadEvidencias();
  }
  Future<void> _loadUser() async {
    final u = await SessionStorage().readUser();
    if (!mounted) return;
    setState(() => _user = u);
  }
  Future<void> _loadEvidencias() async {
    setState(() {
      _loadingEvidencias = true;
      _errorEvidencias = null;
    });

    final res = await _repo.listarEvidenciasFecha(
      idVehiculo: widget.idVehiculo
    );

    if (!mounted) return;

    if (res.isError || res.data == null) {
      setState(() {
        _loadingEvidencias = false;
        _errorEvidencias = res.message ?? 'No se pudo cargar la lista de evidencias.';
        _evidencias = const [];
      });
      return;
    }

    setState(() {
      _loadingEvidencias = false;
      _evidencias = res.data!;
    });
  }
  @override
  void dispose() {
    _kmCtrl.dispose();
    _litrosCtrl.dispose();
    _precioCtrl.dispose();
    super.dispose();
  }

  String? _intValidator(String? v, String label) {
    if (v == null || v.trim().isEmpty) return 'Ingresa $label';
    final n = int.tryParse(v);
    if (n == null) return '$label debe ser un número entero';
    if (n < 0) return '$label no puede ser negativo';
    return null;
  }
  String? _floatValidator(String? v, String label) {
    if (v == null || v.trim().isEmpty) return 'Ingresa $label';
    final n = double.tryParse(v.replaceAll(',', '.')); // soporta coma/pto
    if (n == null) return '$label debe ser un número';
    if (n < 0) return '$label no puede ser negativo';
    return null;
  }
  Future<void> _submit() async {
    if (_user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesión no disponible. Inicia sesión nuevamente.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final km = int.parse(_kmCtrl.text.trim());
    final litros = int.parse(_litrosCtrl.text.trim());
    final precio = double.parse(_precioCtrl.text.trim().replaceAll(',', '.'));

    final req = CarroCargaRequest(
      idUsuario: _user!.idUsuario,
      km: km,
      litros: litros,
      precioLitro: precio,
      idVehiculo: widget.idVehiculo,
    );

    setState(() => _sending = true);
    final resp = await _repo.registrarCarga(req);
    if (!mounted) return;
    setState(() => _sending = false);

    final msg = resp.message ?? (resp.isError ? 'No se pudo registrar la carga.' : 'Carga registrada.');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

    if (!resp.isError) {
      _loadEvidencias();
      Navigator.pop(context);
    }
  }
  Future<void> _verFoto(String rutaArchivo) async {
    setState(() => _downloadingFoto = true);

    final res = await _repo.descargarEvidenciaFoto(rutaArchivo: rutaArchivo);
    if (!mounted) return;
    setState(() => _downloadingFoto = false);

    if (res.isError || res.data == null) {
      final msg = res.message ?? 'No se pudo descargar la imagen.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }

    final Uint8List bytes = res.data!;
    await showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 4,
            child: Image.memory(bytes, fit: BoxFit.contain),
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    final hintDecimals = 'Usa punto o coma para decimales';

    return Scaffold(
      appBar: AppBar(
        title: Text('Nueva carga • Vehículo #${widget.idVehiculo}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- FORM ---
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _kmCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Kilometraje Actual (INT)',
                      prefixIcon: Icon(Icons.speed),
                    ),
                    validator: (v) => _intValidator(v, 'kilometraje actual'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _litrosCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Litros (INT)',
                      prefixIcon: Icon(Icons.local_gas_station),
                    ),
                    validator: (v) => _intValidator(v, 'litros'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _precioCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Precio por Litro (FLOAT)',
                      prefixIcon: const Icon(Icons.attach_money),
                      helperText: hintDecimals,
                    ),
                    validator: (v) => _floatValidator(v, 'precio por litro'),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _sending ? null : _submit,
                      icon: _sending
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.send),
                      label: const Text('Enviar'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),

            // --- EVIDENCIAS ---
            Row(
              children: [
                Text(
                  'Evidencias de hoy',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Actualizar evidencias',
                  onPressed: _loadingEvidencias ? null : _loadEvidencias,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),

            if (_loadingEvidencias)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )
            else if (_errorEvidencias != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_errorEvidencias!, textAlign: TextAlign.center),
              )
            else if (_evidencias.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No hay evidencias registradas para la fecha.'),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _evidencias.map((e) {
                    return OutlinedButton.icon(
                      onPressed: _downloadingFoto ? null : () => _verFoto(e.rutaArchivo),
                      icon: const Icon(Icons.image),
                      label: Text(e.nombre, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                ),

            if (_downloadingFoto) const SizedBox(height: 12),
            if (_downloadingFoto) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
