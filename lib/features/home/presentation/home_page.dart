import 'package:flutter/material.dart';
import '../../auth/models/user_model.dart';
import '../../carro/presentation/carro_page.dart';
import '../../ordenes/presentation/ordenes_page.dart';
import '../../auth/presentation/login_page.dart';
import '../../../core/storage/session_storage.dart';

class HomePage extends StatefulWidget {
  final UserModel user;
  const HomePage({super.key, required this.user});


  @override
  State<HomePage> createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> {
  int _index = 0;

  Future<void> _logout() async {
    await SessionStorage().clear(); // limpia la “cookie” (SharedPreferences)
    if (!mounted) return;
    // Navegación segura: elimina el stack (no permite volver con back)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
    );
  }
  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que deseas salir de tu cuenta?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salir')),
        ],
      ),
    );
    if (ok == true) await _logout();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CarroPage(user: widget.user),
      OrdenesPage(user: widget.user),
    ];


    return Scaffold(
      appBar: AppBar(
        title: const Text('Logística'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesion',
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                accountName: Text('Usuario'),
                accountEmail: Text('Correo'),
                currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
              ),
              ListTile(
                leading: const Icon(Icons.local_shipping),
                title: const Text('Carro'),
                selected: _index == 0,
                onTap: () {
                  setState(() => _index = 0);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.assignment),
                title: const Text('Órdenes'),
                selected: _index == 1,
                onTap: () {
                  setState(() => _index = 1);
                  Navigator.pop(context);
                },
              ),
              const Spacer(),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Cerrar sesión'),
                onTap: _confirmLogout,
              ),
            ],
          ),
        ),
      ),
      body: pages[_index],
    );
  }
}