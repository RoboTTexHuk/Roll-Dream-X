import 'package:flutter/material.dart';

class RollDreamXLoader extends StatefulWidget {
  const RollDreamXLoader({Key? key}) : super(key: key);

  @override
  State<RollDreamXLoader> createState() => _RollDreamXLoaderState();
}

class _RollDreamXLoaderState extends State<RollDreamXLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Color?> _color;

  static const Color _gold = Color(0xFFFFD700); // Золото

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _color = ColorTween(begin: Colors.white, end: _gold).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: AnimatedBuilder(
          animation: _color,
          builder: (context, _) {
            final c = _color.value ?? Colors.white;
            return Text(
              'Roll dream x',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                shadows: [
                  Shadow(
                    color: c.withOpacity(0.45),
                    blurRadius: 24,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}