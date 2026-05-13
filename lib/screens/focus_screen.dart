import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../services/storage_service.dart';
import '../widgets/mascot.dart';

class FocusScreen extends StatefulWidget {
  final String userName;
  const FocusScreen({Key? key, required this.userName}) : super(key: key);

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  int _selectedMinutes = 25;
  int _secondsRemaining = 25 * 60;
  bool _isRunning = false;
  Timer? _timer;

  void _startTimer() {
    setState(() {
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _stopTimer();
        _saveSession();
        _showCompletionDialog();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resetTimer() {
    _stopTimer();
    setState(() {
      _secondsRemaining = _selectedMinutes * 60;
    });
  }

  void _saveSession() async {
    await StorageService.addFocusSession(_selectedMinutes);
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Time's Up!"),
        content: Text("Great job, ${widget.userName}! You focused for $_selectedMinutes minutes. Time to take a break."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetTimer();
            },
            child: const Text("Done"),
          )
        ],
      )
    );
  }

  String get _timeString {
    int minutes = _secondsRemaining ~/ 60;
    int seconds = _secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double percent = 1 - (_secondsRemaining / (_selectedMinutes * 60));

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Focus Time',
                style: GoogleFonts.playfairDisplay(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              CircularPercentIndicator(
                radius: 120.0,
                lineWidth: 15.0,
                percent: percent.clamp(0.0, 1.0),
                center: Text(
                  _timeString,
                  style: GoogleFonts.montserrat(fontSize: 48, fontWeight: FontWeight.bold),
                ),
                progressColor: Colors.green,
                backgroundColor: Colors.green.withOpacity(0.2),
                circularStrokeCap: CircularStrokeCap.round,
              ),
              const SizedBox(height: 40),
              if (!_isRunning)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [5, 25, 60].map((mins) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: ActionChip(
                        label: Text('$mins min'),
                        backgroundColor: _selectedMinutes == mins ? Colors.green : Colors.grey[200],
                        labelStyle: TextStyle(color: _selectedMinutes == mins ? Colors.white : Colors.black),
                        onPressed: () {
                          setState(() {
                            _selectedMinutes = mins;
                            _secondsRemaining = mins * 60;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_isRunning)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                      onPressed: _startTimer,
                      child: const Text('Start', style: TextStyle(color: Colors.white, fontSize: 18)),
                    )
                  else
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                      onPressed: _stopTimer,
                      child: const Text('Pause', style: TextStyle(color: Colors.white, fontSize: 18)),
                    ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
                    onPressed: _resetTimer,
                    child: const Text('Reset', style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                ],
              ),
              const Spacer(),
              // Mascot is focusing!
              LeafBuddyMascot(
                lookAngle: 0.0,
                weather: 'Sunny',
                userName: widget.userName,
                isFocusing: _isRunning,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
