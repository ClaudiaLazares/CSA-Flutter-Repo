import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/config/api_config.dart';
import '../../../core/network/http_client.dart';
import '../../auth/models/user_model.dart';

class CarroArranquePage extends StatefulWidget {
  final UserModel user;
  const CarroArranquePage({super.key, required this.user});

  @override
  State<CarroArranquePage> createState() => _CarroArranquePageState();
}

class _CarroArranquePageState extends State<CarroArranquePage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _picker = ImagePicker();
  XFile? _photo;
  bool _sending = false;
  String? _error;
  late final HttpClient _httpLogistica;

  @override
  void initState() {
    super.initState();
    _httpLogistica = HttpClient(baseUrl: ApiConfig.baseUrlPrueba);
  }

  Future<void> _takePhoto() async {
    final img =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (img != null) setState(() => _photo = img);
  }

  Future<Position> _ensureLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Activa el GPS para continuar.');
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied)
        throw Exception('Permiso de ubicación denegado.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permiso de ubicación denegado permanentemente.');
    }
    return Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    if (_photo == null) {
      setState(() => _error = 'Toma una fotografía antes de enviar.');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final pos = await _ensureLocation();
      final ubicacion = '${pos.latitude},${pos.longitude}';
      final file = File(_photo!.path);

      final res = await _httpLogistica.postMultipart(
        LogisticaEndpoints.carroArranque,
        fields: {
          'Nombre': _nombreCtrl.text.trim(),
          'UsuarioID': widget.user.idUsuario.toString(),
          'Ubicacion': ubicacion, // "lat,lon"
        },
        files: [
          MultipartFileAttachment.file(
            field: 'file',
            file: File(_photo!.path),
            filename: File(_photo!.path).uri.pathSegments.last,
            // contentType: MediaType('image', 'jpeg'), // opcional
          ),
        ],
      );
      final status = res.statusCode;
      final body = res.body;
      final isError = body?['isError'] == true;
      final message = (body?['message'] as String?) ??
          (status == 400 ? 'Solicitud inválida.' : 'Operación realizada.');

      // Muestra siempre el message del backend
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

      if (!isError && status == 200) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carro • Arranque')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(labelText: 'Comentario'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ingresa un comentario'
                    : null,
              ),
              const SizedBox(height: 16),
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
              ],
              const SizedBox(height: 16),
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
              ],
              FilledButton.icon(
                onPressed: _sending ? null : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
                label: const Text('Enviar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
