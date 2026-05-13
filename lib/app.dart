import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'screens/home_screen.dart';
import 'screens/focus_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/storage_service.dart';

class LeafBuddyMainApp extends StatefulWidget {
  final bool isDarkMode;
  const LeafBuddyMainApp({Key? key, required this.isDarkMode}) : super(key: key);

  @override
  State<LeafBuddyMainApp> createState() => _LeafBuddyMainAppState();
}

class _LeafBuddyMainAppState extends State<LeafBuddyMainApp> {
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _needsOnboarding = true;
  String _userName = '';
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
    _playLofiMusic();
  }

  void _checkOnboarding() async {
    final name = await StorageService.getUserName();
    if (name != null && name.isNotEmpty) {
      setState(() {
        _userName = name;
        _needsOnboarding = false;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _playLofiMusic() async {
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('lofi.mp3'), volume: 0.3);
  }

  void _completeOnboarding(String name) async {
    await StorageService.setUserName(name);
    setState(() {
      _userName = name;
      _needsOnboarding = false;
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
    }

    if (_needsOnboarding) {
      return MaterialApp(
        title: 'Leafy\'s World',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          textTheme: GoogleFonts.montserratTextTheme(),
        ),
        home: OnboardingScreen(onComplete: _completeOnboarding),
      );
    }

    final screens = [
      HomeScreen(userName: _userName),
      FocusScreen(userName: _userName),
      ProfileScreen(userName: _userName),
    ];

    return MaterialApp(
      title: 'Leafy\'s World',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        textTheme: GoogleFonts.montserratTextTheme(),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        textTheme: GoogleFonts.montserratTextTheme(ThemeData.dark().textTheme),
      ),
      themeMode: widget.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: Colors.green,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.nature_people), label: 'Vibes'),
            BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Focus'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
