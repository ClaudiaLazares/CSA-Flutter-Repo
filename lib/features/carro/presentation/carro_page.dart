import 'package:flutter/material.dart';
import '../../auth/models/user_model.dart';
import 'carro_arranque_page.dart';


class CarroPage extends StatelessWidget {
  final UserModel user;
  const CarroPage({super.key, required this.user});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_shipping, size: 64),
            const SizedBox(height: 16),
            Text('Carro – Bienvenido, ${user.alias ?? user.login}')
          ],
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