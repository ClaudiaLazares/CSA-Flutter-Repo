import 'package:flutter/material.dart';
import '../../auth/models/user_model.dart';
import 'carro_arranque_page.dart';
import '../../carro_combustible/presentation/carro_combustible_page.dart';

class CarroPage extends StatelessWidget {
  final UserModel user;
  const CarroPage({super.key, required this.user});


  @override
  Widget build(BuildContext context) {
    final vehiculos = user.idVehiculo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carro'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: vehiculos.isEmpty
        ? const Center(child: Text('No hay vehiculos Asignados.'))
        : GridView.builder(
          itemCount: vehiculos.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 4 / 3
          ),
          itemBuilder: (context,index){
            final id = vehiculos[index];
            return _VehiculoCard(
              idVehiculo: id,
              onTap:(){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder:(_)=>CarroCombustiblePage(
                        idVehiculo: id
                      )
                  )
                );
              }
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CarroArranquePage(user: user)),
        ),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Arranque'),
      ),
    );
  }
}
class _VehiculoCard extends StatelessWidget {
  final int idVehiculo;
  final VoidCallback? onTap;

  const _VehiculoCard({
    required this.idVehiculo,
    this.onTap,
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
              const Icon(Icons.local_shipping, size: 18),
              const SizedBox(height: 10),
              Text(
                'Vehículo',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '#$idVehiculo',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}