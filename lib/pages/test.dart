import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Calculs(),
    );
  }
}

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
      this._rslt = this._op1 + this._op2;
    });
  }

  void sub() {
    setState(() {
      this._rslt = this._op1 - this._op2;
    });
  }

  void div() {
    setState(() {
      this._rslt = this._op1 / this._op2;
    });
  }

  void mul() {
    setState(() {
      this._rslt = this._op1 * this._op2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.calculate_outlined, color: Colors.green, size: 45),
            SizedBox(width: 15),
            Text('Calculs',
                style: TextStyle(fontSize: 45, color: Colors.green)),
          ],
        ),
        backgroundColor: Colors.amberAccent,
      ),
      drawer: Drawer(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              TextField(
                controller: c1,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Taper un nombre',
                ),
                maxLength: 25,
                style: TextStyle(fontSize: 25, color: Colors.green),
                onChanged: (text) {
                  this._op1 = double.tryParse(text) ?? 0;
                },
              ),
              SizedBox(height: 15),
              TextField(
                controller: c2,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Taper un nombre',
                ),
                maxLength: 25,
                style: TextStyle(fontSize: 25, color: Colors.green),
                onChanged: (text) {
                  this._op2 = double.tryParse(text) ?? 0;
                },
              ),
              SizedBox(height: 15),
              Row(
                children: [
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: add,
                    child: Text('+',
                        style: TextStyle(fontSize: 25, color: Colors.green)),
                  ),
                  SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: sub,
                    child: Text('-',
                        style: TextStyle(fontSize: 25, color: Colors.green)),
                  ),
                  SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: div,
                    child: Text('/',
                        style: TextStyle(fontSize: 25, color: Colors.green)),
                  ),
                  SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: mul,
                    child: Text('*',
                        style: TextStyle(fontSize: 25, color: Colors.green)),
                  ),
                ],
              ),
              SizedBox(height: 15),
              Text('$_rslt',
                  style: TextStyle(fontSize: 35, color: Colors.red)),
            ],
          ),
        ),
      ),
    );
  }
}