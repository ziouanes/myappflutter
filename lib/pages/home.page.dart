import 'package:flutter/material.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  Widget carte(
      BuildContext context, IconData icon, String titre, String route) {
    return Card(
      elevation: 5,
      color: Colors.amberAccent,
      margin: const EdgeInsets.all(10),
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 45),
        title: Text(titre,
            style: const TextStyle(fontSize: 30, color: Colors.green)),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.green),
        onTap: () {
          Navigator.pushNamed(context, route);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.home_filled, color: Colors.green, size: 45),
            SizedBox(width: 15),
            Text('Home', style: TextStyle(fontSize: 45, color: Colors.green)),
          ],
        ),
        backgroundColor: Colors.amberAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: ListView(
          children: [
            carte(context, Icons.calculate_outlined, 'Calculs', '/calcule'),
            carte(context, Icons.image, 'Media', '/media'),
            carte(context, Icons.wb_sunny_outlined, 'Weather', '/weather'),
            carte(context, Icons.school, 'Students', '/students'),
            carte(context, Icons.menu_book, 'Courses', '/courses'),
          ],
        ),
      ),
    );
  }
}
