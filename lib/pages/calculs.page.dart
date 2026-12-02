import 'package:flutter/material.dart';

class Calculs extends StatefulWidget {
  const Calculs({super.key});

  @override
  State<Calculs> createState() => _CalculsState();
}

class _CalculsState extends State<Calculs> {
  double _op1 = 0;
  double _op2 = 0;
  double _rslt = 0;
  TextEditingController c1 = TextEditingController();
  TextEditingController c2 = TextEditingController();

  void add() {
    setState(() {
      _rslt = _op1 + _op2;
    });
  }

  void sub() {
    setState(() {
      _rslt = _op1 - _op2;
    });
  }

  void div() {
    setState(() {
      _rslt = _op1 / _op2;
    });
  }

  void mul() {
    setState(() {
      _rslt = _op1 * _op2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.calculate_outlined, color: Colors.green, size: 45),
            SizedBox(width: 15),
            Text('Calculs',
                style: TextStyle(fontSize: 45, color: Colors.green)),
          ],
        ),
        backgroundColor: Colors.amberAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: c1,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Taper un nombre',
              ),
              maxLength: 25,
              style: const TextStyle(fontSize: 25, color: Colors.green),
              onChanged: (text) {
                _op1 = double.tryParse(text) ?? 0;
              },
            ),
            const SizedBox(height: 15),
            TextField(
              controller: c2,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Taper un nombre',
              ),
              maxLength: 25,
              style: const TextStyle(fontSize: 25, color: Colors.green),
              onChanged: (text) {
                _op2 = double.tryParse(text) ?? 0;
              },
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: add,
                  child: const Text('+',
                      style: TextStyle(fontSize: 25, color: Colors.green)),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: sub,
                  child: const Text('-',
                      style: TextStyle(fontSize: 25, color: Colors.green)),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: div,
                  child: const Text('/',
                      style: TextStyle(fontSize: 25, color: Colors.green)),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: mul,
                  child: const Text('*',
                      style: TextStyle(fontSize: 25, color: Colors.green)),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text('$_rslt',
                style: const TextStyle(fontSize: 35, color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
