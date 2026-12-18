import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../data/countries.dart';

// OpenWeatherMap API key, passed at build time:
// flutter run --dart-define=OPENWEATHER_API_KEY=your_key
const String _apiKey = String.fromEnvironment('OPENWEATHER_API_KEY');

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
  late City _city = _selected.cities.first;

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Uri get _url => Uri.https('api.openweathermap.org', '/data/2.5/weather', {
        'lat': '${_city.lat}',
        'lon': '${_city.lon}',
        'appid': _apiKey,
        'units': 'metric',
      });

  void _selectCountry(Country? country) {
    if (country == null) return;
    _selected = country;
    _selectCity(country.cities.first);
  }

  void _selectCity(City? city) {
    if (city == null) return;
    _searchController.clear(); // ready for the next search
    setState(() {
      _city = city;
      // Clear the values of the previous city
      _counrty = _temp = _pres = _hum = null;
    });
    _getWeatherData();
  }

  void _getWeatherData() {
    final requested = _city;
    http.get(_url).then((response) {
      // Ignore the answer if the page was closed or another city was chosen
      if (!mounted || requested != _city) return;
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
      if (!mounted || requested != _city) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de charger la météo')),
      );
    });
  }

  // Lowercase without accents, so that "fes" finds "Fès"
  String _normalize(String text) {
    const accents = 'àâäáãçéèêëíîïóôöõúùûü';
    const letters = 'aaaaaceeeeiiioooouuuu';
    return text
        .trim()
        .toLowerCase()
        .split('')
        .map((c) => accents.contains(c) ? letters[accents.indexOf(c)] : c)
        .join();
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
              // Search bar for the cities of the selected country
              DropdownMenu<City>(
                key: ValueKey(_selected.code),
                controller: _searchController,
                expandedInsets: EdgeInsets.zero,
                menuHeight: 300,
                enableFilter: true,
                requestFocusOnTap: true,
                leadingIcon: const Icon(Icons.search),
                label: const Text('Rechercher une ville'),
                filterCallback: (entries, filter) => entries
                    .where((e) =>
                        _normalize(e.label).contains(_normalize(filter)))
                    .toList(),
                dropdownMenuEntries: _selected.cities
                    .map((city) =>
                        DropdownMenuEntry<City>(value: city, label: city.name))
                    .toList(),
                onSelected: _selectCity,
              ),
              SizedBox(height: 15),
              Text(
                'Ville : ${_city.name}',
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
