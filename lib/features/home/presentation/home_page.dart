import 'package:flutter/material.dart';
import '../../auth/models/user_model.dart';
import '../../carro/presentation/carro_page.dart';
import '../../ordenes/presentation/ordenes_page.dart';


class HomePage extends StatefulWidget {
  final UserModel user;
  const HomePage({super.key, required this.user});


  @override
  State<HomePage> createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> {
  int _index = 0;


  @override
  Widget build(BuildContext context) {
    final pages = [
      CarroPage(user: widget.user),
      OrdenesPage(user: widget.user),
    ];


    return Scaffold(
      appBar: AppBar(title: const Text('Logística')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(widget.user.nombre),
              accountEmail: Text(widget.user.correo ?? widget.user.login),
              currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping),
              title: const Text('Carro'),
              selected: _index == 0,
              onTap: () {
                setState(() => _index = 0);
                Navigator.pop(context); // cierra el Drawer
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
          ],
        ),
      ),
      body: pages[_index],
    );
  }
}