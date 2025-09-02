import 'dart:convert';

import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'package:weather_app/data.dart';
import 'package:weather_app/services/fetch_location.dart';
import 'package:geolocator/geolocator.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> userLocation;
  Future<Map<String, dynamic>> weatherData = Future.value({});
  double? lat;
  double? lon;
  String errorMessage = '';
  Future<Map<String, dynamic>> getCurrentWeatherData() async {
    if (lat == null || lon == null) {
      throw "Location permission is required to fetch weather data.";
    }
    try {
      final weatherUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&units=metric&APPID=$openWeatherApiKey',
      );
      final forecastUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&units=metric&APPID=$openWeatherApiKey',
      );
      final weatherResponse = await http
          .get(weatherUrl)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception(
                'Connection timed out. Check your internet connection.',
              );
            },
          );
      final weatherData = json.decode(weatherResponse.body);
      final forecastResponse = await http
          .get(forecastUrl)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception(
                'Connection timed out. Check your internet connection.',
              );
            },
          );
      final forecastData = json.decode(forecastResponse.body);
      if (weatherResponse.statusCode != 200 ||
          forecastResponse.statusCode != 200) {
        throw "Server Request Error Occurred. Please reload.";
      }
      final data = {'weather': weatherData, 'forecast': forecastData};
      return data;
    } catch (e) {
      throw "An unexpected Error Occurred.\nCheck your internet connection & reload.";
    }
  }

  IconData getWeatherIcon(String status) {
    switch (status) {
      case "Thunderstorm":
        return Icons.flash_on;
      case "Drizzle":
      case "Rain":
        return Icons.grain;
      case "Snow":
        return Icons.ac_unit;
      case "Mist":
      case "Fog":
      case "Haze":
      case "Clouds":
        return Icons.cloud;
      case "Clear":
        return Icons.sunny;
      default:
        return Icons.help_outline;
    }
  }

  @override
  void initState() {
    super.initState();
    userLocation = getUserLocation();
    userLocation.then((locationData) {
      if (locationData.containsKey("error")) {
        setState(() {
          errorMessage = locationData["error"];
          lat = null;
          lon = null;
        });
      } else {
        setState(() {
          lat = locationData["latitude"];
          lon = locationData["longitude"];
          errorMessage = '';
          weatherData = getCurrentWeatherData();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Weather App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Always re-request location on refresh
              userLocation = getUserLocation();
              userLocation.then((locationData) {
                if (locationData.containsKey("error")) {
                  setState(() {
                    errorMessage = locationData["error"];
                    lat = null;
                    lon = null;
                  });
                } else {
                  setState(() {
                    lat = locationData["latitude"];
                    lon = locationData["longitude"];
                    errorMessage = '';
                    weatherData = getCurrentWeatherData();
                  });
                }
              });
            },
          ),
        ],
      ),
      body: errorMessage.isNotEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    errorMessage,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (errorMessage.toLowerCase().contains(
                    'denied forever',
                  )) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 16.0,
                        left: 24.0,
                        right: 24.0,
                      ),
                      child: Text(
                        'To use this app, you must enable location permissions in your device settings.\n\nGo to: Settings > Apps > Weather App > Permissions > Location, and set it to "Allow while using the app" or "Allow".',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.settings),
                        label: Text('Open App Settings'),
                        onPressed: () async {
                          await Geolocator.openAppSettings();
                        },
                      ),
                    ),
                  ],
                ],
              ),
            )
          : FutureBuilder(
              future: weatherData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      snapshot.error.toString(),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }
                if (!snapshot.hasData ||
                    snapshot.data == null ||
                    snapshot.data!['weather'] == null ||
                    snapshot.data!['forecast'] == null) {
                  return Center(
                    child: Text(
                      'Loading the weather data .....',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }
                final forecastData = snapshot.data!['forecast'];
                final weatherData = snapshot.data!['weather'];
                final temp = weatherData['main']['temp'];
                final weatherStatus = weatherData['weather'][0]['main'];
                final humidity = weatherData['main']['humidity'];
                final windSpeed = weatherData['wind']['speed'];
                final pressure = weatherData['main']['pressure'];
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //main card
                      SizedBox(
                        width: double.infinity,
                        child: Card(
                          color: Color(0xFF2C2932),
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(16.0),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16.0),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 7.0,
                                sigmaY: 7.0,
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Column(
                                  children: [
                                    Text(
                                      '${temp.toStringAsFixed(1)}°C',
                                      style: TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12.0),
                                    Icon(
                                      getWeatherIcon(weatherStatus),
                                      size: 48,
                                    ),
                                    const SizedBox(height: 12.0),
                                    Text(
                                      weatherStatus,
                                      style: TextStyle(fontSize: 20),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      //forecast
                      const Text(
                        'Hourly Forecast',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (int i = 0; i < 7; i++)
                              HourlyForecastCard(
                                time: forecastData['list'][i + 1]['dt_txt']
                                    .toString()
                                    .substring(11, 16),
                                icon: getWeatherIcon(
                                  forecastData['list'][i +
                                      1]['weather'][0]['main'],
                                ),
                                temperature:
                                    '${forecastData['list'][i + 1]['main']['temp'].toStringAsFixed(1)}°C',
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      //additional information
                      const Text(
                        'Additional Information',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          AdditionalInfoItem(
                            icon: Icons.water_drop,
                            label: "Humidity",
                            value: "${humidity.toString()}%",
                          ),
                          AdditionalInfoItem(
                            icon: Icons.air,
                            label: "Wind Speed",
                            value: "${windSpeed.toString()} m/s",
                          ),
                          AdditionalInfoItem(
                            icon: Icons.beach_access,
                            label: "Pressure",
                            value: "${pressure.toString()} hPa",
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class AdditionalInfoItem extends StatelessWidget {
  const AdditionalInfoItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32),
        const SizedBox(height: 8.0),
        Text(label, style: TextStyle(fontSize: 16)),
        const SizedBox(height: 8.0),
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({
    super.key,
    required this.time,
    required this.icon,
    required this.temperature,
  });

  final String time;
  final IconData icon;
  final String temperature;
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      color: Color(0xFF2C2932),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.0)),
        child: Column(
          children: [
            Text(
              time,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            Icon(icon, size: 32),
            const SizedBox(height: 8.0),
            Text(temperature, style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
