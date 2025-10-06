import 'package:flutter/material.dart';
import 'capture_foto_page.dart';

enum CombustibleCaptureType {
  bombaInicio,
  odometroInicio,
  ticketCompra,
  bombaFin,
  odometroFin,
}

class CarroCombustiblePage extends StatelessWidget {
  final int idVehiculo;
  final String? userName; // opcional, por si quieres mostrarlo
  const CarroCombustiblePage({super.key, required this.idVehiculo, this.userName});

  @override
  Widget build(BuildContext context) {
    final items = <_TipoItem>[
      _TipoItem(
        type: CombustibleCaptureType.bombaInicio,
        title: 'Bomba (Inicio)',
        icon: Icons.local_gas_station,
      ),
      _TipoItem(
        type: CombustibleCaptureType.odometroInicio,
        title: 'Odómetro (Inicio)',
        icon: Icons.speed,
      ),
      _TipoItem(
        type: CombustibleCaptureType.ticketCompra,
        title: 'Ticket de compra',
        icon: Icons.receipt_long,
      ),
      _TipoItem(
        type: CombustibleCaptureType.bombaFin,
        title: 'Bomba (Fin)',
        icon: Icons.local_gas_station_outlined,
      ),
      _TipoItem(
        type: CombustibleCaptureType.odometroFin,
        title: 'Odómetro (Fin)',
        icon: Icons.av_timer,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Combustible • Vehículo #$idVehiculo')
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 4 / 3,
          ),
          itemBuilder: (context, index) {
            final it = items[index];
            return _TipoCard(
              title: it.title,
              icon: it.icon,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaptureFotoPage(
                      idVehiculo: idVehiculo,
                      type: it.type,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TipoItem {
  final CombustibleCaptureType type;
  final String title;
  final IconData icon;
  _TipoItem({required this.type, required this.title, required this.icon});
}

class _TipoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const _TipoCard({required this.title, required this.icon, required this.onTap});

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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
