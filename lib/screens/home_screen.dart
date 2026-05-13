import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/weather_service.dart';
import '../services/storage_service.dart';
import '../widgets/mascot.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({Key? key, required this.userName}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  String _weather = 'Sunny';
  String _vibe = 'Forest';
  bool _isLoading = true;
  Timer? _weatherCycleTimer;

  final Map<String, String> _vibeImages = {
    'River': 'assets/bg_river.png',
    'Beach': 'assets/bg_beach.png',
    'Forest': 'assets/bg_forest.png',
    'Lake': 'assets/bg_lake.png',
    'Mountain': 'assets/bg_mountain.png',
    'Meadow': 'assets/bg_meadow.png',
  };

  final List<String> _weatherCycle = ['Sunny', 'Cloudy', 'Rain', 'Thunderstorm'];
  int _weatherIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() async {
    final savedVibe = await StorageService.getSelectedVibe();
    final realWeather = await WeatherService.getCurrentWeather();
    setState(() {
      _vibe = savedVibe;
      _weather = realWeather;
      _isLoading = false;
      _weatherIndex = _weatherCycle.indexOf(_weather) != -1 ? _weatherCycle.indexOf(_weather) : 0;
    });

    // Simulate weather change every 10 minutes if user stays on this screen
    _weatherCycleTimer = Timer.periodic(const Duration(minutes: 10), (timer) {
      setState(() {
        _weatherIndex = (_weatherIndex + 1) % _weatherCycle.length;
        _weather = _weatherCycle[_weatherIndex];
      });
    });
  }

  void _changeVibe(String newVibe) async {
    await StorageService.setSelectedVibe(newVibe);
    setState(() {
      _vibe = newVibe;
    });
  }

  @override
  void dispose() {
    _weatherCycleTimer?.cancel();
    super.dispose();
  }

  Widget _buildWeatherOverlay() {
    if (_weather == 'Rain') {
      return Container(
        color: Colors.blueGrey.withOpacity(0.3),
        // Simplistic rain simulation using image/GIF or custom painter would go here. 
        // For performance and clean code, a slight tint and moving dots can simulate it.
      );
    } else if (_weather == 'Thunderstorm') {
      return Container(
        color: Colors.black45,
      );
    } else if (_weather == 'Cloudy') {
      return Container(
        color: Colors.white24,
      );
    }
    return const SizedBox.shrink(); // Sunny
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Vibe
          AnimatedSwitcher(
            duration: const Duration(seconds: 1),
            child: Image.asset(
              _vibeImages[_vibe]!,
              key: ValueKey<String>(_vibe),
              fit: BoxFit.cover,
            ),
          ),
          
          // Weather Overlay
          AnimatedSwitcher(
            duration: const Duration(seconds: 2),
            child: _buildWeatherOverlay(),
          ),

          // Top UI
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${widget.userName}',
                      style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, shadows: [const Shadow(blurRadius: 5, color: Colors.black54)]),
                    ),
                    Text(
                      'Current Weather: $_weather',
                      style: const TextStyle(color: Colors.white70, fontSize: 16, shadows: [Shadow(blurRadius: 3, color: Colors.black)]),
                    )
                  ],
                ),
                DropdownButton<String>(
                  value: _vibe,
                  dropdownColor: Colors.black87,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  underline: const SizedBox(),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  items: _vibeImages.keys.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) _changeVibe(newValue);
                  },
                )
              ],
            ),
          ),

          // Mascot
          Positioned(
            bottom: 30,
            right: 30,
            child: LeafBuddyMascot(
              lookAngle: 0.0,
              weather: _weather,
              userName: widget.userName,
            ),
          )
        ],
      ),
    );
  }
}
