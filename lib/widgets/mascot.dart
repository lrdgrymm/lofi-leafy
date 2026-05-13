import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LeafBuddyMascot extends StatefulWidget {
  final double lookAngle;
  final String weather;
  final String userName;
  final bool isFocusing;

  const LeafBuddyMascot({
    Key? key,
    required this.lookAngle,
    required this.weather,
    required this.userName,
    this.isFocusing = false,
  }) : super(key: key);

  @override
  State<LeafBuddyMascot> createState() => _LeafBuddyMascotState();
}

class _LeafBuddyMascotState extends State<LeafBuddyMascot> with TickerProviderStateMixin {
  late AnimationController _idleAnimController;
  late Animation<double> _idleFloat;
  
  late AnimationController _jumpAnimController;
  late Animation<double> _jumpAnim;

  String? _currentBubbleMsg;
  Timer? _bubbleTimer;

  final List<String> _casualMessages = [
    "You're doing great!",
    "Don't forget to drink water 💧",
    "I'm so proud of you!",
    "Take a deep breath...",
    "Let's focus!"
  ];

  @override
  void initState() {
    super.initState();
    _idleAnimController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _idleFloat = Tween<double>(begin: -5, end: 5).animate(CurvedAnimation(parent: _idleAnimController, curve: Curves.easeInOutSine));

    _jumpAnimController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _jumpAnim = Tween<double>(begin: 0, end: -30).animate(CurvedAnimation(parent: _jumpAnimController, curve: Curves.elasticOut));

    _startRandomBubbles();
  }

  void _startRandomBubbles() {
    _bubbleTimer = Timer.periodic(const Duration(seconds: 45), (timer) {
      if (widget.isFocusing) return;
      setState(() {
        final randomMsg = _casualMessages[Random().nextInt(_casualMessages.length)];
        _currentBubbleMsg = "Hi ${widget.userName}, $randomMsg";
      });
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) setState(() { _currentBubbleMsg = null; });
      });
    });
  }

  void _triggerJump() {
    _jumpAnimController.forward(from: 0).then((_) {
      _jumpAnimController.reverse();
    });
    setState(() {
      _currentBubbleMsg = "Yay! ❤️";
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() { _currentBubbleMsg = null; });
    });
  }

  @override
  void dispose() {
    _idleAnimController.dispose();
    _jumpAnimController.dispose();
    _bubbleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_currentBubbleMsg != null)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)]
            ),
            child: Text(
              _currentBubbleMsg!,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
            ),
          ),
        GestureDetector(
          onTap: _triggerJump,
          child: AnimatedBuilder(
            animation: Listenable.merge([_idleAnimController, _jumpAnimController]),
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _idleFloat.value + _jumpAnim.value),
                child: Transform.rotate(
                  angle: widget.lookAngle,
                  child: child,
                ),
              );
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                SvgPicture.asset(
                  'assets/leaf_happy.svg',
                  width: 120,
                  height: 120,
                ),
                if (widget.weather == 'Rain' || widget.weather == 'Thunderstorm')
                  const Positioned(
                    top: -10,
                    right: -10,
                    child: Icon(Icons.umbrella, color: Colors.blueAccent, size: 50),
                  ),
                if (widget.isFocusing)
                  const Positioned(
                    bottom: 0,
                    child: Icon(Icons.menu_book, color: Colors.brown, size: 40),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
