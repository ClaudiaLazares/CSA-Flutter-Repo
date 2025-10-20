import 'package:flutter/material.dart';
import '../../../core/config/service_locator.dart';
import '../data/combustible_repository.dart';
import '../models/tipo_evidencia_model.dart';
import 'capture_foto_page.dart';
import '../../carro_cargas/presentation/carro_cargas_page.dart';

class CarroCombustiblePage extends StatefulWidget {
  final int idVehiculo;
  final String? userName; // opcional

  const CarroCombustiblePage({
    super.key,
    required this.idVehiculo,
    this.userName,
  });

  @override
  State<CarroCombustiblePage> createState() => _CarroCombustiblePageState();
}

class _CarroCombustiblePageState extends State<CarroCombustiblePage> {
  final _repo = locator<CombustibleRepository>();

  List<TipoEvidenciaModel> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await _repo.getTipoEvidencias();
    if (!mounted) return;

    if (res.isError || res.data == null) {
      setState(() {
        _loading = false;
        _error = res.message ?? 'No fue posible cargar los tipos de evidencia.';
      });
      return;
    }

    setState(() {
      _loading = false;
      _items = res.data!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Combustible • Vehículo #${widget.idVehiculo}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : (_error != null)
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        )
            : (_items.isEmpty)
            ? const Center(child: Text('No hay tipos de evidencia disponibles.'))
            : GridView.builder(
          itemCount: _items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 4 / 3,
          ),
          itemBuilder: (context, index) {
            final it = _items[index];
            return _TipoCard(
              title: it.nombre,
              icon: _pickIcon(it.nombre),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaptureFotoPage(
                      idVehiculo: widget.idVehiculo,
                      tipoEvidenciaId: it.id,     // 👈 manda Id
                      tipoEvidenciaNombre: it.nombre,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CarroCargasPage(
                idVehiculo: widget.idVehiculo, // 👈 pasamos el id del vehículo
              ),
            ),
          );
        },
        icon: const Icon(Icons.local_gas_station),
        label: const Text('Agregar carga'),
      ),
    );
  }

  IconData _pickIcon(String nombre) {
    final n = nombre.toLowerCase();
    if (n.contains('bomba') && n.contains('inicio')) return Icons.local_gas_station;
    if (n.contains('bomba') && n.contains('fin')) return Icons.local_gas_station_outlined;
    if (n.contains('odometro') && n.contains('inicio')) return Icons.speed;
    if (n.contains('odometro') && n.contains('fin')) return Icons.av_timer;
    if (n.contains('ticket')) return Icons.receipt_long;
    return Icons.photo_camera; // default
  }
}

class _TipoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _TipoCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 44),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
