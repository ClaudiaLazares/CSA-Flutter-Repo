import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/config/service_locator.dart';
import '../../../core/storage/session_storage.dart';
import '../../auth/models/user_model.dart';
import '../data/combustible_repository.dart';

class CaptureFotoPage extends StatefulWidget {
  final int idVehiculo;
  final int tipoEvidenciaId;
  final String tipoEvidenciaNombre;

  const CaptureFotoPage({
    super.key,
    required this.idVehiculo,
    required this.tipoEvidenciaId,
    required this.tipoEvidenciaNombre
  });

  @override
  State<CaptureFotoPage> createState() => _CaptureFotoPageState();
}

class _CaptureFotoPageState extends State<CaptureFotoPage> {
  final _picker = ImagePicker();
  late final CombustibleRepository _repo;

  XFile? _photo;
  bool _sending = false;
  String? _error;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _repo = locator<CombustibleRepository>();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final u = await SessionStorage().readUser();
    if (!mounted) return;
    setState(() => _user = u);
  }

  Future<void> _takePhoto() async {
    final img = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (img != null) {
      setState(() => _photo = img);
    }
  }

  Future<Position> _ensureLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw Exception('Activa el GPS para continuar.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Permiso de ubicación denegado.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permiso de ubicación denegado permanentemente.');
    }
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> _send() async {
    if (_user == null) {
      setState(() => _error = 'Sesión no disponible. Inicia sesión nuevamente.');
      return;
    }
    if (_photo == null) {
      setState(() => _error = 'Primero toma una fotografía.');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final pos = await _ensureLocation();
      final ubicacion = '${pos.latitude},${pos.longitude}';

      final res = await _repo.uploadEvidenciaCombustible(
        usuarioId: _user!.idUsuario,
        vehiculoId: widget.idVehiculo,
        tipoEvidenciaId: widget.tipoEvidenciaId,
        photoFile: File(_photo!.path),
        ubicacion: ubicacion
      );

      final msg = res.message ?? (res.isError ? 'Error al enviar.' : 'Enviado correctamente.');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

      if (!res.isError) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.tipoEvidenciaNombre} • Vehículo #${widget.idVehiculo}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: _takePhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Tomar fotografía'),
            ),
            const SizedBox(height: 12),
            if (_photo != null) ...[
              const Text('Vista previa:'),
              const SizedBox(height: 8),
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.file(File(_photo!.path), fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.refresh),
                label: const Text('Repetir foto'),
              ),
            ],
            const SizedBox(height: 16),
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.send),
              label: const Text('Enviar'),
            ),
          ],
        ),
      ),
    );
  }
}
