# Demo Flutter

A multi-page Flutter demo app with a home menu, a simple calculator, an image demo page and a weather page that fetches live conditions from the OpenWeatherMap API for cities in 20 countries.

## Features

- **Home**: menu of cards that open the other pages through named routes
- **Calculs**: enter two numbers and add, subtract, divide or multiply them
- **Media**: displays a local image asset (`images/logo.png`) and an image loaded from the network
- **Weather**:
  - choose a country from a dropdown with its flag (Morocco is selected by default)
  - search and pick a city of that country; the search ignores accents (for example, "fes" finds "Fès")
  - shows the city, country code, temperature (°C), pressure (hPa) and humidity (%)
  - refresh button to reload the current data, and an error message if the request fails
- Country and city data (names and coordinates) stored locally in `lib/data/countries.dart`

The interface labels on the weather page are in French.

## Tech Stack

- Flutter (SDK constraint `>=3.41.0`) and Dart (`^3.11.0`)
- Material Design widgets
- `http` package for the REST call to OpenWeatherMap
- `flutter_lints` for static analysis
- Country flags loaded from flagsapi.com

## Project Structure

```
lib/
├── main.dart              # MaterialApp and route table (/home, /calcule, /media, /weather)
├── data/
│   └── countries.dart     # Country and City models with coordinates
└── pages/
    ├── home.page.dart
    ├── calculs.page.dart
    ├── media.page.dart
    ├── Weather.page.dart
    └── test.dart          # Standalone calculator prototype
images/
└── logo.png
```

Platform folders for Android, iOS, web and Windows are included.

## Getting Started

### Prerequisites

- Flutter SDK 3.41 or newer
- An OpenWeatherMap API key for the weather page

### Installation

```bash
flutter pub get
```

### Configuration

The weather request is built in `lib/pages/Weather.page.dart` (the `_url` getter). The OpenWeatherMap API key is not stored in the code; pass your own key when you run or build the app:

```bash
flutter run --dart-define=OPENWEATHER_API_KEY=your_key
```

### Run

```bash
flutter run
```

To run in a browser:

```bash
flutter run -d chrome
```

## Usage

1. The app opens on the **Home** page.
2. Tap **Calculs**, **Media** or **Weather** to open a page; use the back arrow to return.
3. On the **Weather** page, select a country, then type or choose a city to load its current weather. Tap the refresh button to reload.
