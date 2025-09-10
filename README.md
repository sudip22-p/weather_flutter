# Weather App

Weather App is a Flutter application that provides real-time weather updates using your device’s location. It is designed to be simple, fast, and user-friendly.

## Highlights

- Uses Geolocator to fetch device location
- Fetches weather data from OpenWeatherMap API
- HTTP package for API requests

## Features

- Current weather information based on location
- Weather forecast (multi-day)
- Error handling for location permissions and services
- Clean and simple interface

## How Location Works

The app uses the following logic to get your location:

- Checks if location services are enabled
- Requests location permissions if not already granted
- Handles denied and permanently denied permissions
- Fetches latitude and longitude using Geolocator

## Screenshots

<table>
	<tr>
		<td colspan="2" align="center"><img src="assets/screenshots/weather_1.jpg" width="300"></td>
	</tr>
	<tr>
		<td><img src="assets/screenshots/weather_3.jpg" width="300"></td>
		<td><img src="assets/screenshots/weather_4.jpg" width="300"></td>
	</tr>
</table>
