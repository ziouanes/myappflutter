import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../data/countries.dart';

class Weather extends StatefulWidget {
  const Weather({super.key});

  @override
  State<Weather> createState() => _WeatherState();
}

class _WeatherState extends State<Weather> {
  var _counrty;
  var _temp;
  var _pres;
  var _hum;
  dynamic _weatherData;

  // Country selected in the list (Morocco by default)
  Country _selected = countries.firstWhere((c) => c.code == 'MA');

  Uri get _url => Uri.https('api.openweathermap.org', '/data/2.5/weather', {
        'q': '${_selected.city},${_selected.code}',
        'appid': 'cf532cd2aced266e16de172022b99f79',
        'units': 'metric',
      });

  void _selectCountry(Country? country) {
    if (country == null) return;
    setState(() {
      _selected = country;
      // Clear the values of the previous country
      _counrty = _temp = _pres = _hum = null;
    });
    _getWeatherData();
  }

  void _getWeatherData() {
    final requested = _selected;
    http.get(_url).then((response) {
      // Ignore the answer if the page was closed or another country was chosen
      if (!mounted || requested != _selected) return;
      if (response.statusCode != 200) {
        throw Exception('Erreur ${response.statusCode}');
      }
      setState(() {
        _weatherData = jsonDecode(response.body);
        if (_weatherData['sys']['country'] == 'EH') {
          _counrty = 'MA';
        } else {
          _counrty = _weatherData['sys']['country'];
        }

        _temp = _weatherData['main']['temp'];
        _pres = _weatherData['main']['pressure'];
        _hum = _weatherData['main']['humidity'];
      });
    }).catchError((onError) {
      debugPrint('$onError');
      if (!mounted || requested != _selected) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de charger la météo')),
      );
    });
  }

  Widget _flag(Country country) {
    return Image.network(
      country.flagUrl,
      width: 40,
      height: 40,
      // flagsapi.com does not allow CORS: on the web, use an <img> element
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.flag, size: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Weather',
          style: TextStyle(fontSize: 35, color: Colors.black),
        ),
        backgroundColor: Colors.blue,
        // No "leading" icon here, so the back arrow to /home stays visible
        actions: [
          Icon(Icons.ac_unit_outlined, size: 35),
          SizedBox(width: 15),
        ],
      ),
      body: Center(
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              DropdownButton<Country>(
                value: _selected,
                isExpanded: true,
                menuMaxHeight: 400,
                items: countries.map((country) {
                  return DropdownMenuItem<Country>(
                    value: country,
                    child: Row(
                      children: [
                        _flag(country),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            country.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: _selectCountry,
              ),
              SizedBox(height: 15),
              Text(
                'Ville : ${_selected.city}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 35, color: Colors.green),
              ),
              SizedBox(height: 15),
              Text(
                'Pays : ${_counrty ?? '-'}',
                style: TextStyle(fontSize: 35, color: Colors.green),
              ),
              SizedBox(height: 15),
              Text(
                'Temp : ${_temp ?? '-'} °C',
                style: TextStyle(fontSize: 35, color: Colors.green),
              ),
              SizedBox(height: 15),
              Text(
                'Pression : ${_pres ?? '-'} hPa',
                style: TextStyle(fontSize: 35, color: Colors.green),
              ),
              SizedBox(height: 15),
              Text(
                'Humidité : ${_hum ?? '-'} %',
                style: TextStyle(fontSize: 35, color: Colors.green),
              ),
              SizedBox(height: 15),
              ElevatedButton(
                onPressed: _getWeatherData,
                child: Icon(Icons.update, size: 35, color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
