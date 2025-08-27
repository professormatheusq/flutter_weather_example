class WeatherModel {
  final String description;
  final double temperature;
  final double feelsLike;
  final double windSpeed;
  final String icon;
  final String city;

  WeatherModel({
    required this.description,
    required this.temperature,
    required this.feelsLike,
    required this.windSpeed,
    required this.icon,
    required this.city,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      description: json['weather'][0]['description'],
      temperature: json['main']['temp'].toDouble(),
      feelsLike: json['main']['feels_like'].toDouble(),
      windSpeed: json['wind']['speed'].toDouble(),
      icon: json['weather'][0]['icon'],
      city: json['name'],
    );
  }

  // Factory para WeatherAPI
  factory WeatherModel.fromWeatherApi(Map<String, dynamic> json) {
    return WeatherModel(
      description: json['current']['condition']['text'],
      temperature: (json['current']['temp_c'] as num).toDouble(),
      feelsLike: (json['current']['feelslike_c'] as num).toDouble(),
      windSpeed: (json['current']['wind_kph'] as num).toDouble(),
      icon: 'https:${json['current']['condition']['icon']}',
      city: json['location']['name'],
    );
  }
}
