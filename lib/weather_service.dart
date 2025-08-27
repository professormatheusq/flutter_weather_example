import 'dart:convert';
import 'package:http/http.dart' as http;
import 'weather_model.dart';

class WeatherService {
  final String apiKey = 'd2a0edea6f434b1e873201636252608';

  Future<WeatherModel> fetchWeather(String city) async {
    final url = Uri.parse(
      'https://api.weatherapi.com/v1/current.json?key=$apiKey&q=$city&lang=pt',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return WeatherModel.fromWeatherApi(data);
    } else {
      try {
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['error']['message'] ?? 'Erro ao buscar clima',
        );
      } catch (_) {
        throw Exception('Erro ao buscar clima');
      }
    }
  }
}
