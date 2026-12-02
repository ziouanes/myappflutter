import 'package:flutter/material.dart';

class Media extends StatelessWidget {
  const Media({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.start, color: Colors.green, size: 45),
            SizedBox(width: 15),
            Text('Media', style: TextStyle(fontSize: 45, color: Colors.green)),
          ],
        ),
        backgroundColor: Colors.amberAccent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Text('Image Asset!!!',
                  style: TextStyle(fontSize: 25, color: Colors.green)),
              const SizedBox(height: 25),
              Image.asset('images/logo.png', width: 250),
              const SizedBox(height: 25),
              const Text('Image Network!!!',
                  style: TextStyle(fontSize: 25, color: Colors.green)),
              const SizedBox(height: 25),
              Image.network(
                  'https://docs.flutter.dev/assets/images/dash/dash-fainting.gif'),
            ],
          ),
        ),
      ),
    );
  }
}
