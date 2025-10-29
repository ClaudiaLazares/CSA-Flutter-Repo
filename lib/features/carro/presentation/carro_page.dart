import 'dart:convert'; // Para decodificar Base64
import 'dart:typed_data'; // Para Uint8List (bytes de la imagen)
import 'package:flutter/material.dart';
import '/core/config/service_locator.dart';
import '/core/models/api_response.dart';
import '/features/carro/data/carro_repository.dart';
import '/features/carro/models/carro_model.dart';
import '../../auth/models/user_model.dart';
import '../../carro_combustible/presentation/carro_combustible_page.dart';

class CarroPage extends StatefulWidget {
  final UserModel user;
  const CarroPage({super.key, required this.user});

  @override
  State<CarroPage> createState() => _CarroPageState();
}

class _CarroPageState extends State<CarroPage> {
  // 2. Variable para guardar el Future de nuestra petición
  late final Future<ApiResponse<List<CarroModel>>> _vehiculosFuture;

  @override
  void initState() {
    super.initState();
    final carroRepo = locator<CarroRepository>();
    _vehiculosFuture = carroRepo.getVehiculos(widget.user.idUsuario);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carro'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        // 4. Usamos FutureBuilder para manejar los estados
        child: FutureBuilder<ApiResponse<List<CarroModel>>>(
          future: _vehiculosFuture,
          builder: (context, snapshot) {
            // Estado: Cargando
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            // Estado: Error (de red o del backend)
            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isError) {
              final message = snapshot.data?.message ?? snapshot.error.toString();
              return Center(child: Text('Error: $message'));
            }

            // Estado: Éxito
            final vehiculos = snapshot.data!.data;

            // Éxito, pero la lista está vacía
            if (vehiculos == null || vehiculos.isEmpty) {
              return const Center(child: Text('No hay vehiculos Asignados.'));
            }

            // Éxito y tenemos datos, construimos el GridView
            return GridView.builder(
              itemCount: vehiculos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 4 / 5), // Ajusta esto para la foto
              itemBuilder: (context, index) {
                final carro = vehiculos[index]; // Ahora tenemos el modelo completo
                return _VehiculoCard(
                  carro: carro, // 5. Pasamos el CarroModel completo
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CarroCombustiblePage(
                          idVehiculo: carro.idVehiculo, // Usamos el id del modelo
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// --- 6. _VehiculoCard TOTALMENTE ACTUALIZADA ---
class _VehiculoCard extends StatelessWidget {
  final CarroModel carro; // Recibe el CarroModel
  final VoidCallback? onTap;

  const _VehiculoCard({
    required this.carro,
    this.onTap,
  });

  // --- Helper para decodificar la imagen Base64 de forma segura ---
  Widget _buildImage(String? base64String) {
    // Si no hay foto, muestra un ícono
    if (base64String == null || base64String.isEmpty) {
      return const Icon(Icons.local_shipping, size: 48, color: Colors.grey);
    }
    try {
      // Decodifica la imagen
      final Uint8List bytes = base64Decode(base64String);
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        // Evita parpadeos si la imagen se recarga
        gaplessPlayback: true,
      );
    } catch (e) {
      // Si el Base64 está corrupto, muestra un ícono de error
      return const Icon(Icons.broken_image, size: 48, color: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          // Apila la imagen encima del texto
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Parte de la Imagen ---
            Expanded(
              flex: 3, // La imagen ocupa más espacio
              child: Container(
                color: Colors.grey.shade200,
                child: _buildImage(carro.fotoBase64),
              ),
            ),
            // --- Parte del Texto ---
            Expanded(
              flex: 2, // El texto ocupa menos espacio
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Muestra el nombre del vehículo
                    Text(
                      carro.vehiculo,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 2, // Por si el nombre es largo
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Muestra el ID del vehículo
                    Text(
                      '#${carro.idVehiculo}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}