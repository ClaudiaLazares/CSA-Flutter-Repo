import 'package:flutter/material.dart';
import '../../auth/models/user_model.dart';


class OrdenesPage extends StatelessWidget {
  final UserModel user;
  const OrdenesPage({super.key, required this.user});


  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.assignment, size: 64),
          const SizedBox(height: 16),
          Text('Órdenes de ${user.idUsuario ?? '—'}')
        ],
      ),
    );
  }
}