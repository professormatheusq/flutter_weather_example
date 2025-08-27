import 'weather_model.dart';
import 'weather_service.dart';

class WeatherController {
  final WeatherService _service;
  final List<String> _history = [];

  WeatherController(this._service);

  List<String> get history => List.unmodifiable(_history);

  Future<WeatherModel?> getWeather(String city) async {
    if (city.trim().isEmpty) return null;
    try {
      final model = await _service.fetchWeather(city);
      _addToHistory(model.city);
      return model;
    } catch (e) {
      return null;
    }
  }

  void _addToHistory(String city) {
    // Garante que o nome da cidade seja salvo corretamente (com acentos)
    final normalized = city;
    if (_history.contains(normalized)) _history.remove(normalized);
    _history.insert(0, normalized);
    if (_history.length > 5) _history.removeLast();
  }
}
