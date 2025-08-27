import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'weather_controller.dart';
import 'weather_service.dart';
import 'weather_model.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _cityController = TextEditingController();
  final WeatherController _controller = WeatherController(WeatherService());
  WeatherModel? _weather;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCurrentLocationWeather();
  }

  Future<void> _loadCurrentLocationWeather() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      final city = placemarks.first.locality;
      if (city != null) {
        _cityController.text = city;
        await _getWeather(city);
      }
    } catch (e) {
      setState(() => _error = 'Não foi possível obter localização');
    }
  }

  Future<void> _getWeather([String? city]) async {
    setState(() {
      _error = null;
      _weather = null;
    });
    final model = await _controller.getWeather(city ?? _cityController.text);
    setState(() {
      if (model == null) {
        _error = 'Erro ao buscar clima';
      } else {
        _weather = model;
      }
    });
  }

  Widget _buildWeatherInfo() {
    if (_error != null) {
      return Text(_error!, style: const TextStyle(color: Colors.red));
    }
    if (_weather == null) {
      return const Text('Nenhuma informação carregada');
    }
    return Column(
      children: [
        Text(
          _weather!.city,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        Image.network(
          _weather!.icon,
          width: 100,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.image_not_supported, size: 80),
        ),
        Text(_weather!.description, style: const TextStyle(fontSize: 18)),
        Text(
          'Temperatura: ${_weather!.temperature.toStringAsFixed(1)}°C',
          style: const TextStyle(fontSize: 16),
        ),
        Text(
          'Sensação térmica: ${_weather!.feelsLike.toStringAsFixed(1)}°C',
          style: const TextStyle(fontSize: 16),
        ),
        Text(
          'Vento: ${_weather!.windSpeed} km/h',
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consultar Clima')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'Digite o nome da cidade',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
              ),
              onSubmitted: (_) => _getWeather(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _getWeather,
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar Clima'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _loadCurrentLocationWeather,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Usar localização atual'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildWeatherInfo(),
            const SizedBox(height: 32),
            if (_controller.history.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Últimas cidades:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Wrap(
                    spacing: 8,
                    children: _controller.history
                        .map(
                          (city) => ActionChip(
                            label: Text(
                              city,
                              style: const TextStyle(fontSize: 14),
                            ),
                            onPressed: () {
                              _cityController.text = city;
                              _getWeather(city);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
