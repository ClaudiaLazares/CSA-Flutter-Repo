import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'carro_combustible_page.dart';

class CaptureFotoPage extends StatefulWidget {
  final int idVehiculo;
  final CombustibleCaptureType type;

  const CaptureFotoPage({
    super.key,
    required this.idVehiculo,
    required this.type,
  });

  @override
  State<CaptureFotoPage> createState() => _CaptureFotoPageState();
}

class _CaptureFotoPageState extends State<CaptureFotoPage> {
  final _picker = ImagePicker();
  XFile? _photo;
  bool _sending = false;

  String get _titulo {
    switch (widget.type) {
      case CombustibleCaptureType.bombaInicio:
        return 'Bomba (Inicio)';
      case CombustibleCaptureType.odometroInicio:
        return 'Odómetro (Inicio)';
      case CombustibleCaptureType.ticketCompra:
        return 'Ticket de compra';
      case CombustibleCaptureType.bombaFin:
        return 'Bomba (Fin)';
      case CombustibleCaptureType.odometroFin:
        return 'Odómetro (Fin)';
    }
  }

  Future<void> _takePhoto() async {
    final img = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (img != null) {
      setState(() => _photo = img);
    }
  }

  Future<void> _sendMock() async {
    if (_photo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero toma una fotografía.')),
      );
      return;
    }
    setState(() => _sending = true);

    // Simulación de envío (sin endpoint)
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _sending = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Enviada "${_titulo}" para Vehículo #${widget.idVehiculo} (mock)'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${_titulo} • Vehículo #${widget.idVehiculo}'),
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
            FilledButton.icon(
              onPressed: _sending ? null : _sendMock,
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
